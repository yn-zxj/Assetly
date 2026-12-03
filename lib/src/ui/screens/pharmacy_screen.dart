import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import 'category_management_screen.dart';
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
                if (taking.isNotEmpty) ...[
                  _ProgressCard(completed: completed, total: taking.length),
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
  const _ProgressCard({required this.completed, required this.total});
  final int completed, total;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0.0 : completed / total;
    return ShadCard(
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

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.medicine});
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final done = state.wasTakenToday(medicine);
    return ShadCard(
      onTap: () => _openMedicineDetail(context, medicine),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppBadge(
            medicine.slots.firstOrNull ?? '--:--',
            icon: LucideIcons.clock3,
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
                  medicine.dosageInstructions.isEmpty
                      ? '未填写服用/使用说明'
                      : medicine.dosageInstructions,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: done
                ? null
                : () async {
                    await state.takeDose(medicine);
                    if (context.mounted) {
                      showTopNotice(context, '${medicine.name} 已完成今日打卡');
                    }
                  },
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 35),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(
              done ? '已打卡' : '打卡',
              style: const TextStyle(fontSize: 11),
            ),
          ),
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
