import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../services/medication_schedule.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import '../widgets/missed_dose_sheet.dart';
import 'category_management_screen.dart';
import 'medication_calendar_screen.dart';
import 'medicine_detail_screen.dart';
import 'medicine_form.dart';

class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({super.key});

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {
  String? filter;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final taking = state.takingMedicines;
    final completed = taking.where(state.wasTakenToday).length;
    final activeFilter =
        filter == '' || state.medicineCategories.any((c) => c.id == filter)
        ? filter
        : null;
    final visible = state.medicines.where((medicine) {
      final category = state.categoryForMedicine(medicine);
      return activeFilter == null || (category?.id ?? '') == activeFilter;
    }).toList();
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              title: '家庭药箱',
              subtitle: '${state.medicines.length} 种药品 · 本地管理',
              actions: [
                IconAction(
                  icon: LucideIcons.calendarDays,
                  tooltip: '服药打卡日历',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MedicationCalendarScreen(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconAction(
                  icon: LucideIcons.tags,
                  tooltip: '管理药品分类',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CategoryManagementScreen(
                        initialKind: CategoryKind.medicine,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconAction(
                  icon: LucideIcons.plus,
                  tooltip: '添加药品',
                  onPressed: () => showMedicineForm(context),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: pagePadding,
            sliver: SliverList.list(
              children: [
                if (state.missedDoses.isNotEmpty) ...[
                  _MissedDoseBanner(
                    doses: state.missedDoses,
                    onTap: () => showMissedDoseSheet(context, controller: state),
                  ),
                  const SizedBox(height: 12),
                ],
                if (taking.isNotEmpty) ...[
                  _ProgressCard(
                    completed: completed,
                    total: taking.length,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MedicationCalendarScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle('正在服药', subtitle: '当前启用的用药计划'),
                  ...taking.map(
                    (medicine) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ScheduleCard(medicine: medicine),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SectionTitle(
                  '常备家庭药箱',
                  subtitle: '${state.medicines.length} 种药品',
                ),
                PillFilterBar<String?>(
                  value: activeFilter,
                  onChanged: (value) => setState(() => filter = value),
                  options: [
                    const PillFilterOption(null, '全部'),
                    for (final category in state.medicineCategories)
                      PillFilterOption(category.id, category.name),
                    const PillFilterOption('', '未分类'),
                  ],
                ),
                const SizedBox(height: 10),
                if (visible.isEmpty)
                  EmptyState(
                    icon: LucideIcons.pill,
                    title: state.medicines.isEmpty ? '药箱还是空的' : '此分类暂无药品',
                    description: state.medicines.isEmpty
                        ? '添加药品、使用说明、库存和可选的用药提醒'
                        : '选择其他分类查看药品',
                    action: state.medicines.isEmpty
                        ? FilledButton.icon(
                            onPressed: () => showMedicineForm(context),
                            icon: const Icon(LucideIcons.plus, size: 18),
                            label: const Text('添加第一种药品'),
                          )
                        : null,
                  )
                else
                  ...visible.map(
                    (medicine) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _MedicineTile(medicine: medicine),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completed,
    required this.total,
    this.onTap,
  });
  final int completed, total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0.0 : completed / total;
    return ShadCard(
      onTap: onTap,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          context.colors.accent.withValues(alpha: context.isDark ? .24 : .13),
          context.colors.card,
        ],
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 64,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: percent),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => CircularProgressIndicator(
                      value: value,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      backgroundColor: context.colors.muted,
                      color: context.colors.primary,
                    ),
                  ),
                ),
                Text(
                  '${(percent * 100).round()}%',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '今日服药进度',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '$completed / $total 项',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  completed == total ? '今日计划已全部完成' : '打卡会同步扣减库存并写入服药记录',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MissedDoseBanner extends StatelessWidget {
  const _MissedDoseBanner({required this.doses, required this.onTap});
  final List<DoseSlotStatus> doses;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final amber = adaptiveForegroundColor(context, const Color(0xFFD97706));
    final first = doses.first;
    final detail = doses.length == 1
        ? '${first.medicine.name}（${first.slotTime}）${first.overdueLabel}'
        : '${first.medicine.name} 等 ${doses.length} 个时段已过服药时间';
    return ShadCard(
      onTap: onTap,
      borderColor: amber.withValues(alpha: context.isDark ? .48 : .4),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          amber.withValues(alpha: context.isDark ? .18 : .10),
          context.colors.card,
        ],
      ),
      child: Row(
        children: [
          TintedIcon(
            icon: LucideIcons.alarmClockOff,
            color: amber,
            size: 40,
            iconSize: 20,
            radius: AppCorner.md,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '有 ${doses.length} 项漏服待补打',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: amber,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppBadge('去处理', color: amber),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.medicine});
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final done = state.wasTakenToday(medicine);
    final statuses = state.slotStatusesFor(medicine);
    final missed = state.missedDosesFor(medicine);
    final isOverdue = missed.isNotEmpty;
    final nextSlot = state.nextSlotFor(medicine);
    final displaySlot =
        nextSlot?.slotTime ?? (medicine.slots.firstOrNull ?? '--:--');
    final amber = adaptiveForegroundColor(context, const Color(0xFFD97706));
    return ShadCard(
      onTap: () => _openMedicineDetail(context, medicine),
      borderColor: isOverdue
          ? amber.withValues(alpha: context.isDark ? .45 : .38)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppBadge(
                displaySlot,
                icon: LucideIcons.clock3,
                color: isOverdue ? amber : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      isOverdue
                          ? '漏服 · ${missed.first.overdueLabel}'
                          : (medicine.dosageInstructions.isEmpty
                                ? '未填写服用/使用说明'
                                : medicine.dosageInstructions),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isOverdue ? amber : null,
                        fontWeight: isOverdue ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: done
                    ? null
                    : () async {
                        await state.takeDose(
                          medicine,
                          slotTime: nextSlot?.slotTime,
                        );
                        if (context.mounted) {
                          showTopNotice(
                            context,
                            isOverdue
                                ? '${medicine.name}（$displaySlot）已完成补服打卡'
                                : '${medicine.name} 已完成今日打卡',
                          );
                        }
                      },
                style: AppButtonStyles.compactFilled,
                child: Text(done ? '已打卡' : (isOverdue ? '补服' : '打卡')),
              ),
            ],
          ),
          if (statuses.length > 1) ...[
            const SizedBox(height: 9),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final slot in statuses)
                  AppBadge(
                    switch (slot.state) {
                      DoseSlotState.taken => '${slot.slotTime} 已服',
                      DoseSlotState.skipped => '${slot.slotTime} 已跳过',
                      DoseSlotState.overdue => '${slot.slotTime} 漏服',
                      DoseSlotState.upcoming => '${slot.slotTime} 待服',
                    },
                    color: switch (slot.state) {
                      DoseSlotState.taken => context.colors.primary,
                      DoseSlotState.skipped => context.colors.mutedForeground,
                      DoseSlotState.overdue => amber,
                      DoseSlotState.upcoming => context.colors.mutedForeground,
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MedicineTile extends StatelessWidget {
  const _MedicineTile({required this.medicine});
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final days = medicine.daysUntilExpiry;
    final hasExpiry = days != 999999;
    final isExpired = hasExpiry && days < 0;
    final isExpiringSoon = hasExpiry && days >= 0 && days <= 30;
    final errorColor = Theme.of(context).colorScheme.error;
    final amber = context.isDark
        ? const Color(0xFFF59E0B)
        : const Color(0xFFD97706);
    final expiryText = !hasExpiry
        ? '未设置有效期'
        : isExpired
        ? '已过期 ${-days} 天'
        : days == 0
        ? '今天到期'
        : isExpiringSoon
        ? '仅剩 $days 天到期'
        : '$days 天后到期';
    final expiryColor = !hasExpiry
        ? context.colors.mutedForeground
        : isExpired
        ? errorColor
        : isExpiringSoon
        ? amber
        : context.colors.primary;
    final category = AppScope.of(context).categoryForMedicine(medicine);
    return ShadCard(
      padding: const EdgeInsets.all(11),
      borderColor: isExpired ? errorColor.withValues(alpha: .45) : null,
      onTap: () => _openMedicineDetail(context, medicine),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: isExpired
                  ? errorColor.withValues(alpha: .12)
                  : context.colors.muted,
              shape: AppShape.all(AppCorner.md),
            ),
            child: ItemIconArt(resolveMedicineIcon(medicine), size: 26),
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
                        medicine.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isExpired) ...[
                      AppBadge('已过期', color: errorColor),
                      const SizedBox(width: 4),
                    ],
                    AppBadge(category?.name ?? '未分类'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  medicine.dosageInstructions.isEmpty
                      ? '未填写服用/使用说明'
                      : medicine.dosageInstructions,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  '${medicine.locationPath.isEmpty ? '未设置位置' : medicine.locationPath} · 库存 ${medicine.remainingQuantity.toStringAsFixed(0)} ${medicine.unit}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  expiryText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: expiryColor,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _openMedicineDetail(
  BuildContext context,
  Medicine medicine,
) async {
  await Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => MedicineDetailScreen(medicine: medicine)),
  );
}
