import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../services/medication_schedule.dart';
import '../../state/app_controller.dart';
import '../../theme/assetly_theme.dart';
import '../screens/medicine_detail_screen.dart';
import 'common.dart';

/// Displays an interactive catch-up sheet listing today's missed medication
/// slots so the user can check in, snooze, or skip each overdue dose.
Future<void> showMissedDoseSheet(
  BuildContext context, {
  required AppController controller,
}) async {
  if (controller.missedDoses.isEmpty) return;
  await showAssetlySheet<void>(
    context,
    _MissedDoseSheet(controller: controller),
    maxHeight: .82,
  );
  // Prevent re-prompting the same missed doses within this foreground session.
  controller.acknowledgeMissedDoses(controller.missedDoses);
}

class _MissedDoseSheet extends StatefulWidget {
  const _MissedDoseSheet({required this.controller});
  final AppController controller;

  @override
  State<_MissedDoseSheet> createState() => _MissedDoseSheetState();
}

class _MissedDoseSheetState extends State<_MissedDoseSheet> {
  final Set<String> _busyKeys = {};
  final Set<String> _snoozedKeys = {};
  bool _bulkBusy = false;
  bool _popped = false;

  List<DoseSlotStatus> get _visibleDoses => widget.controller.missedDoses
      .where((dose) => !_snoozedKeys.contains(dose.dailyKey))
      .toList();

  Future<void> _takeDose(DoseSlotStatus dose) async {
    if (_busyKeys.contains(dose.dailyKey) || _bulkBusy) return;
    setState(() => _busyKeys.add(dose.dailyKey));
    try {
      await widget.controller.takeDose(
        dose.medicine,
        slotTime: dose.slotTime,
      );
      if (!mounted) return;
      showTopNotice(context, '${dose.medicine.name}（${dose.slotTime}）已补服打卡');
      _closeIfEmpty();
    } finally {
      if (mounted) {
        setState(() => _busyKeys.remove(dose.dailyKey));
      }
    }
  }

  Future<void> _snoozeDose(DoseSlotStatus dose) async {
    if (_busyKeys.contains(dose.dailyKey) || _bulkBusy) return;
    setState(() => _busyKeys.add(dose.dailyKey));
    try {
      await widget.controller.snoozeMissedDose(dose, delayMinutes: 5);
      if (!mounted) return;
      setState(() => _snoozedKeys.add(dose.dailyKey));
      showTopNotice(
        context,
        '已推迟 ${dose.medicine.name}，5 分钟后再次提醒',
        tone: TopNoticeTone.info,
      );
      _closeIfEmpty();
    } finally {
      if (mounted) {
        setState(() => _busyKeys.remove(dose.dailyKey));
      }
    }
  }

  Future<void> _skipDose(DoseSlotStatus dose) async {
    if (_busyKeys.contains(dose.dailyKey) || _bulkBusy) return;
    setState(() => _busyKeys.add(dose.dailyKey));
    try {
      await widget.controller.skipMissedDose(dose);
      if (!mounted) return;
      showTopNotice(
        context,
        '已忽略 ${dose.medicine.name}（${dose.slotTime}），不扣减库存',
        tone: TopNoticeTone.info,
      );
      _closeIfEmpty();
    } finally {
      if (mounted) {
        setState(() => _busyKeys.remove(dose.dailyKey));
      }
    }
  }

  Future<void> _takeAll() async {
    final targets = _visibleDoses;
    if (targets.isEmpty || _bulkBusy) return;
    setState(() => _bulkBusy = true);
    try {
      for (final dose in targets) {
        await widget.controller.takeDose(
          dose.medicine,
          slotTime: dose.slotTime,
        );
      }
      if (!mounted) return;
      showTopNotice(context, '已补服 ${targets.length} 项漏服药物，库存已同步更新');
      if (!_popped) {
        _popped = true;
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _bulkBusy = false);
    }
  }

  void _closeIfEmpty() {
    if (_popped || !mounted || _visibleDoses.isNotEmpty) return;
    _popped = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final doses = _visibleDoses;
        if (doses.isEmpty && !_popped) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _closeIfEmpty());
        }
        final amber = adaptiveForegroundColor(
          context,
          const Color(0xFFD97706),
        );
        return SingleChildScrollView(
          padding: sheetPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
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
                          '漏服补提醒',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '有 ${doses.length} 项服药时间已过，尚未打卡',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final dose in doses) ...[
                _MissedDoseCard(
                  dose: dose,
                  busy: _bulkBusy || _busyKeys.contains(dose.dailyKey),
                  onTake: () => _takeDose(dose),
                  onSnooze: () => _snoozeDose(dose),
                  onSkip: () => _skipDose(dose),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _bulkBusy
                          ? null
                          : () => Navigator.maybePop(context),
                      child: const Text('稍后处理'),
                    ),
                  ),
                  if (doses.length > 1) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _bulkBusy ? null : _takeAll,
                        icon: const Icon(LucideIcons.checkCheck, size: 17),
                        label: const Text('全部补服'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MissedDoseCard extends StatelessWidget {
  const _MissedDoseCard({
    required this.dose,
    required this.busy,
    required this.onTake,
    required this.onSnooze,
    required this.onSkip,
  });

  final DoseSlotStatus dose;
  final bool busy;
  final VoidCallback onTake;
  final VoidCallback onSnooze;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final amber = adaptiveForegroundColor(context, const Color(0xFFD97706));
    final medicine = dose.medicine;
    return ShadCard(
      padding: const EdgeInsets.all(13),
      borderColor: amber.withValues(alpha: context.isDark ? .42 : .35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: amber.withValues(alpha: .12),
                  shape: AppShape.all(AppCorner.md),
                ),
                child: ItemIconArt(resolveMedicineIcon(medicine), size: 24),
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
                        AppBadge(
                          dose.slotTime,
                          icon: LucideIcons.clock3,
                          color: amber,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      dose.overdueLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: amber,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (medicine.dosageInstructions.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        medicine.dosageInstructions.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              TextButton(
                onPressed: busy ? null : onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.mutedForeground,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 36),
                ),
                child: const Text('忽略本次'),
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: busy ? null : onSnooze,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 36),
                ),
                child: const Text('5分钟后'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: busy ? null : onTake,
                style: AppButtonStyles.compactFilled,
                icon: const Icon(LucideIcons.check, size: 15),
                label: const Text('已补服'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
