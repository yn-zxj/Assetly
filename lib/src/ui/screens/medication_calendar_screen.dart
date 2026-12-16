import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../services/medication_schedule.dart';
import '../../services/notification_service.dart';
import '../../state/app_controller.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import 'medicine_detail_screen.dart';

const _tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// Monthly calendar & traceable dose log screen so users can verify whether
/// they actually took or forgot to check in on any date, undo mistaken check-ins
/// (with stock restoration), or backfill missed logs.
class MedicationCalendarScreen extends StatefulWidget {
  const MedicationCalendarScreen({super.key, this.initialMedicineId});

  final String? initialMedicineId;

  @override
  State<MedicationCalendarScreen> createState() =>
      _MedicationCalendarScreenState();
}

class _MedicationCalendarScreenState extends State<MedicationCalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  String? _selectedMedicineId;
  List<MedicationLog> _monthLogs = const [];
  bool _loadingLogs = true;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
    _selectedMedicineId = widget.initialMedicineId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _loadMonthLogs();
  }

  Future<void> _loadMonthLogs() async {
    final state = AppScope.of(context);
    if (mounted) setState(() => _loadingLogs = true);
    try {
      final logs = await state.getMedicationLogsForMonth(
        _focusedMonth,
        medicineId: _selectedMedicineId,
      );
      if (!mounted) return;
      setState(() {
        _monthLogs = logs;
        _loadingLogs = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _monthLogs = const [];
        _loadingLogs = false;
      });
    }
  }

  void _shiftMonth(int delta) {
    final nextMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + delta,
      1,
    );
    final today = DateTime.now();
    final nextSelected =
        nextMonth.year == today.year && nextMonth.month == today.month
        ? DateTime(today.year, today.month, today.day)
        : nextMonth;
    setState(() {
      _focusedMonth = nextMonth;
      _selectedDate = nextSelected;
    });
    _loadMonthLogs();
  }

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() {
      _focusedMonth = DateTime(now.year, now.month, 1);
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
    _loadMonthLogs();
  }

  void _selectMedicine(String? medicineId) {
    if (_selectedMedicineId == medicineId) return;
    setState(() => _selectedMedicineId = medicineId);
    _loadMonthLogs();
  }

  Map<String, List<MedicationLog>> _groupLogsByDate(List<MedicationLog> logs) {
    final grouped = <String, List<MedicationLog>>{};
    for (final log in logs) {
      final raw = log.takenAt.trim();
      if (raw.length < 10) continue;
      final dateKey = raw.substring(0, 10);
      grouped.putIfAbsent(dateKey, () => []).add(log);
    }
    for (final list in grouped.values) {
      list.sort((a, b) => a.takenAt.compareTo(b.takenAt));
    }
    return grouped;
  }

  Future<void> _confirmUndoLog(
    BuildContext context,
    AppController state,
    MedicationLog log,
    Medicine? medicine,
  ) async {
    final isTaken = log.status == 'taken';
    var restoreStock = isTaken && log.quantity > 0;
    final medName = medicine?.name ?? '该药品';
    final unit = medicine?.unit ?? '片';
    final qtyText = formatMedicationQuantity(log.quantity);

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => StatefulBuilder(
            builder: (dialogContext, setLocal) => AlertDialog(
              scrollable: true,
              title: Text(isTaken ? '撤销这条服药记录？' : '删除这条跳过记录？'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTaken
                        ? '将删除「$medName」在 ${_formatFullTime(log.takenAt)} 的打卡记录。'
                        : '将删除「$medName」的跳过标记。',
                  ),
                  if (isTaken && log.quantity > 0) ...[
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('同时退回 $qtyText $unit 库存'),
                      subtitle: const Text('若是误点打卡，建议开启以校准药片余量'),
                      value: restoreStock,
                      onChanged: (v) => setLocal(() => restoreStock = v),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: AppButtonStyles.dialogFilled,
                  child: const Text('确认撤销'),
                ),
              ],
            ),
          ),
        ) ??
        false;
    if (!confirmed || !context.mounted) return;
    await state.deleteMedicationLog(log, restoreStock: restoreStock);
    await _loadMonthLogs();
    if (context.mounted) {
      showTopNotice(
        context,
        restoreStock
            ? '已撤销记录并退回 $qtyText $unit 库存'
            : '已删除该条记录',
      );
    }
  }

  Future<void> _showBackfillSheet(
    BuildContext context,
    AppController state,
  ) async {
    if (state.medicines.isEmpty) {
      showTopNotice(context, '药箱里还没有药品，请先添加药品');
      return;
    }
    var pickedMedicine =
        state.medicines
            .where((m) => m.id == _selectedMedicineId)
            .firstOrNull ??
        state.takingMedicines.firstOrNull ??
        state.medicines.first;
    final defaultSlot = pickedMedicine.slots.firstOrNull;
    final parsedSlot = defaultSlot == null ? null : parseClockSlot(defaultSlot);
    var pickedTime = TimeOfDay(
      hour: parsedSlot?.$1 ?? DateTime.now().hour,
      minute: parsedSlot?.$2 ?? DateTime.now().minute,
    );
    final qtyController = TextEditingController(text: '1');
    var deductStock = true;
    final dateStr = formatIsoDate(_selectedDate);

    final saved = await showAssetlySheet<bool>(
      context,
      StatefulBuilder(
        builder: (sheetContext, setLocal) {
          final timeLabel =
              '${pickedTime.hour.toString().padLeft(2, '0')}:'
              '${pickedTime.minute.toString().padLeft(2, '0')}';
          return SingleChildScrollView(
            padding: sheetPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetHeader(
                  title: '补录服药记录',
                  subtitle: '记录日期：$dateStr · 补录后可随时在日历中溯源',
                ),
                AppSelectField<String>(
                  label: '选择药品',
                  value: pickedMedicine.id,
                  options: [
                    for (final m in state.medicines) SelectOption(m.id, m.name),
                  ],
                  onChanged: (id) {
                    final next = state.medicines
                        .where((m) => m.id == id)
                        .firstOrNull;
                    if (next == null) return;
                    setLocal(() => pickedMedicine = next);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppCorner.md),
                        onTap: () async {
                          final next = await showTimePicker(
                            context: sheetContext,
                            initialTime: pickedTime,
                          );
                          if (next != null) {
                            setLocal(() => pickedTime = next);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: '服药时间',
                            suffixIcon: Icon(LucideIcons.clock3, size: 17),
                          ),
                          child: Text(timeLabel, style: _tabular),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: TextField(
                        controller: qtyController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: '服用数量',
                          suffixText: pickedMedicine.unit,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ShadCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('同时扣减当前库存'),
                    subtitle: Text(
                      '当前库存 ${formatMedicationQuantity(pickedMedicine.remainingQuantity)} ${pickedMedicine.unit}；若已手动校准过库存可关闭',
                    ),
                    value: deductStock,
                    onChanged: (v) => setLocal(() => deductStock = v),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    final qty = double.tryParse(qtyController.text.trim()) ?? 0;
                    if (qty <= 0) {
                      showTopNotice(sheetContext, '请输入大于 0 的服用数量');
                      return;
                    }
                    final takenAt = DateTime(
                      _selectedDate.year,
                      _selectedDate.month,
                      _selectedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    final matchedSlot = pickedMedicine.slots
                        .map(normalizeClockSlot)
                        .whereType<String>()
                        .where((s) => s == timeLabel)
                        .firstOrNull;
                    await state.recordManualDose(
                      medicine: pickedMedicine,
                      takenAt: takenAt,
                      quantity: qty,
                      scheduledAt: matchedSlot ?? '',
                      deductStock: deductStock,
                    );
                    if (sheetContext.mounted) {
                      Navigator.pop(sheetContext, true);
                    }
                  },
                  icon: const Icon(LucideIcons.check, size: 18),
                  label: const Text('确认补录'),
                ),
              ],
            ),
          );
        },
      ),
      maxHeight: .78,
    );
    qtyController.dispose();
    if (saved == true && mounted) {
      await _loadMonthLogs();
      if (context.mounted) {
        showTopNotice(context, '已补录 $dateStr 的服药记录');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final medMap = {for (final m in state.medicines) m.id: m};
    final activeMedicine = _selectedMedicineId == null
        ? null
        : medMap[_selectedMedicineId];
    final grouped = _groupLogsByDate(_monthLogs);
    final selectedKey = formatIsoDate(_selectedDate);
    final selectedLogs = grouped[selectedKey] ?? const <MedicationLog>[];

    final takenLogs = _monthLogs.where((l) => l.status == 'taken').toList();
    final takenDays = takenLogs
        .map((l) => l.takenAt.length >= 10 ? l.takenAt.substring(0, 10) : '')
        .where((d) => d.isNotEmpty)
        .toSet()
        .length;
    final totalConsumed = takenLogs.fold<double>(
      0,
      (sum, log) => sum + log.quantity,
    );
    final unitSuffix = activeMedicine != null ? ' ${activeMedicine.unit}' : ' 份';

    final now = DateTime.now();
    final isCurrentMonth =
        _focusedMonth.year == now.year && _focusedMonth.month == now.month;
    final isFutureDay = _selectedDate.isAfter(
      DateTime(now.year, now.month, now.day),
    );

    return Scaffold(
      appBar: subPageAppBar(
        context,
        title: '服药打卡日历',
        actions: [
          if (!isCurrentMonth)
            TextButton(
              onPressed: _jumpToToday,
              child: const Text('回到今天'),
            ),
        ],
      ),
      body: ListView(
        padding: pagePadding,
        children: [
          if (state.medicines.length > 1) ...[
            PillFilterBar<String?>(
              value: activeMedicine?.id,
              onChanged: _selectMedicine,
              options: [
                const PillFilterOption(null, '全部药品'),
                for (final m in state.medicines) PillFilterOption(m.id, m.name),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: '本月已服',
                  value: '${takenLogs.length} 次',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricCard(
                  label: '打卡天数',
                  value: '$takenDays 天',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricCard(
                  label: '本月消耗',
                  value: '${formatMedicationQuantity(totalConsumed)}$unitSuffix',
                ),
              ),
            ],
          ),
          if (activeMedicine != null) ...[
            const SizedBox(height: 10),
            ShadCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  ItemIconArt(resolveMedicineIcon(activeMedicine), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${activeMedicine.name} · 当前剩余库存 ${formatMedicationQuantity(activeMedicine.remainingQuantity)} ${activeMedicine.unit}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.merge(_tabular),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          _MonthCalendarCard(
            month: _focusedMonth,
            selectedDate: _selectedDate,
            logsByDate: grouped,
            onPrevMonth: () => _shiftMonth(-1),
            onNextMonth: () => _shiftMonth(1),
            onSelectDate: (date) => setState(() => _selectedDate = date),
          ),
          const SizedBox(height: 14),
          SectionTitle(
            '${_selectedDate.month}月${_selectedDate.day}日 溯源明细',
            subtitle: selectedLogs.isEmpty
                ? '当日暂无打卡记录'
                : '共 ${selectedLogs.length} 条记录，点击右侧可撤销纠错',
            trailing: !isFutureDay && state.medicines.isNotEmpty
                ? TextButton.icon(
                    onPressed: () => _showBackfillSheet(context, state),
                    icon: const Icon(LucideIcons.plus, size: 15),
                    label: const Text('补录'),
                  )
                : null,
          ),
          if (_loadingLogs)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (selectedLogs.isEmpty)
            EmptyState(
              icon: LucideIcons.calendarCheck2,
              title: '${_selectedDate.month}月${_selectedDate.day}日暂无服药记录',
              description: isFutureDay
                  ? '未来日期尚未到达服药时间'
                  : '若当天其实已服药但忘了打卡，可点击「补录」补充记录以便核对药片余量',
              action: !isFutureDay && state.medicines.isNotEmpty
                  ? OutlinedButton.icon(
                      onPressed: () => _showBackfillSheet(context, state),
                      icon: const Icon(LucideIcons.plus, size: 16),
                      label: const Text('补录当日打卡'),
                    )
                  : null,
            )
          else
            for (final log in selectedLogs) ...[
              _TraceLogTile(
                log: log,
                medicine: medMap[log.medicineId],
                onUndo: () => _confirmUndoLog(
                  context,
                  state,
                  log,
                  medMap[log.medicineId],
                ),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _MonthCalendarCard extends StatelessWidget {
  const _MonthCalendarCard({
    required this.month,
    required this.selectedDate,
    required this.logsByDate,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime month;
  final DateTime selectedDate;
  final Map<String, List<MedicationLog>> logsByDate;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday - 1; // Monday = 1 -> 0 blanks
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final today = DateTime.now();
    final todayKey = formatIsoDate(today);
    final selectedKey = formatIsoDate(selectedDate);
    final amber = adaptiveForegroundColor(context, const Color(0xFFD97706));

    return ShadCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: '上个月',
                onPressed: onPrevMonth,
                icon: const Icon(LucideIcons.chevronLeft, size: 18),
              ),
              Expanded(
                child: Text(
                  '${month.year}年${month.month}月',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.merge(_tabular),
                ),
              ),
              IconButton(
                tooltip: '下个月',
                onPressed: onNextMonth,
                icon: const Icon(LucideIcons.chevronRight, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final w in const ['一', '二', '三', '四', '五', '六', '日'])
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < rowCount; row++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final cellIndex = row * 7 + col;
                          final dayNumber = cellIndex - leadingBlanks + 1;
                          if (dayNumber < 1 || dayNumber > daysInMonth) {
                            return const SizedBox(height: 42);
                          }
                          final cellDate = DateTime(
                            month.year,
                            month.month,
                            dayNumber,
                          );
                          final key = formatIsoDate(cellDate);
                          final dayLogs = logsByDate[key] ?? const [];
                          final takenCount = dayLogs
                              .where((l) => l.status == 'taken')
                              .length;
                          final skippedOnly =
                              takenCount == 0 && dayLogs.isNotEmpty;
                          final isSelected = key == selectedKey;
                          final isToday = key == todayKey;

                          final bgColor = isSelected
                              ? context.colors.primary
                              : takenCount > 0
                              ? context.colors.primary.withValues(
                                  alpha: context.isDark ? .18 : .10,
                                )
                              : Colors.transparent;
                          final textColor = isSelected
                              ? context.colors.onPrimary
                              : isToday
                              ? context.colors.primary
                              : Theme.of(context).colorScheme.onSurface;
                          final dotColor = isSelected
                              ? context.colors.onPrimary
                              : takenCount > 0
                              ? context.colors.primary
                              : skippedOnly
                              ? amber
                              : Colors.transparent;

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSelectDate(cellDate),
                            child: Container(
                              height: 42,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: ShapeDecoration(
                                color: bgColor,
                                shape: AppShape.all(
                                  AppCorner.md,
                                  border: isToday && !isSelected
                                      ? context.colors.primary.withValues(
                                          alpha: .65,
                                        )
                                      : null,
                                  width: isToday && !isSelected ? 1.2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.1,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: textColor,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  if (takenCount > 1)
                                    Text(
                                      '×$takenCount',
                                      style: TextStyle(
                                        fontSize: 9,
                                        height: 1,
                                        fontWeight: FontWeight.w700,
                                        color: dotColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    )
                                  else
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: dotColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: context.colors.primary, label: '已服药'),
              const SizedBox(width: 14),
              _LegendDot(color: amber, label: '仅跳过'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _TraceLogTile extends StatelessWidget {
  const _TraceLogTile({
    required this.log,
    required this.medicine,
    required this.onUndo,
  });

  final MedicationLog log;
  final Medicine? medicine;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final isTaken = log.status == 'taken';
    final amber = adaptiveForegroundColor(context, const Color(0xFFD97706));
    final badgeColor = isTaken ? context.colors.primary : amber;
    final unit = medicine?.unit ?? '片';
    final qtyText = formatMedicationQuantity(log.quantity);
    final slotLabel = log.scheduledAt.trim().isEmpty
        ? '手动 / 自由打卡'
        : '计划时段 ${log.scheduledAt.trim()}';

    return ShadCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: badgeColor.withValues(alpha: .12),
              shape: AppShape.all(AppCorner.md),
            ),
            child: medicine != null
                ? ItemIconArt(resolveMedicineIcon(medicine!), size: 22)
                : Icon(
                    isTaken ? LucideIcons.pill : LucideIcons.ban,
                    size: 19,
                    color: badgeColor,
                  ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        medicine?.name ?? '已删除药品',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppBadge(
                      isTaken ? '已服 -$qtyText$unit' : '已跳过',
                      color: badgeColor,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '打卡时间 ${_formatFullTime(log.takenAt)} · $slotLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.merge(_tabular),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: '撤销记录',
            onPressed: onUndo,
            icon: Icon(
              LucideIcons.undo2,
              size: 18,
              color: context.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatFullTime(String iso) {
  final dt = DateTime.tryParse(iso.trim());
  if (dt == null) return iso;
  return '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}:'
      '${dt.second.toString().padLeft(2, '0')}';
}
