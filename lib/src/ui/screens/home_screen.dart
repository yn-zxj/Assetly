import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import '../widgets/hero_silk_backdrop.dart';
import '../widgets/missed_dose_sheet.dart';
import 'item_detail_screen.dart';
import 'smart_entry_screen.dart';

const _tabularStyle = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// Curated, visually distinct category palette that harmonizes with all 7
/// Assetly themes and adapts cleanly to Dark mode via [adaptiveForegroundColor].
const _categoryPalette = <Color>[
  Color(0xFF2E7CF6), // Azure
  Color(0xFF10B981), // Emerald
  Color(0xFF8B5CF6), // Violet
  Color(0xFFF59E0B), // Amber
  Color(0xFFEC4899), // Rose
  Color(0xFF06B6D4), // Cyan
  Color(0xFF6366F1), // Indigo
  Color(0xFFF97316), // Coral
];

Color _categoryColor(
  BuildContext context,
  String name,
  int index, {
  Map<String, Color>? configuredColors,
}) {
  if (name == '未分类' || name == '其他') {
    return context.isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
  }
  final configured = configuredColors?[name];
  final base = configured ?? _categoryPalette[index % _categoryPalette.length];
  return adaptiveForegroundColor(context, base);
}

Map<String, Color> _distinctConfiguredCategoryColors(
  List<Category> categories,
) {
  final parsed = <String, Color>{};
  final counts = <int, int>{};
  for (final c in categories) {
    final color = _parseHexColor(c.color);
    if (color == null) continue;
    // Skip default neutral zinc/gray placeholder colors so categories get
    // distinct palette hues instead of monochrome bars.
    final hsl = HSLColor.fromColor(color);
    if (hsl.saturation < 0.14) continue;
    parsed[c.name] = color;
    counts.update(color.toARGB32(), (v) => v + 1, ifAbsent: () => 1);
  }
  // Only honor configured colors that are unique across categories.
  return {
    for (final entry in parsed.entries)
      if ((counts[entry.value.toARGB32()] ?? 0) == 1) entry.key: entry.value,
  };
}

Color? _parseHexColor(String raw) {
  final cleaned = raw.trim().replaceFirst('#', '');
  if (cleaned.length != 6) return null;
  final value = int.tryParse(cleaned, radix: 16);
  if (value == null) return null;
  return Color(0xFF000000 | value);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<double> _scrollParallax = ValueNotifier<double>(0.0);
  bool _heroVisible = true;

  @override
  void dispose() {
    _scrollParallax.dispose();
    super.dispose();
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final pixels = notification.metrics.pixels;
    final nextParallax = (pixels / 240.0).clamp(0.0, 1.0);
    if ((nextParallax - _scrollParallax.value).abs() > 0.002) {
      _scrollParallax.value = nextParallax;
    }
    final nextVisible = pixels < 260.0;
    if (nextVisible != _heroVisible) {
      setState(() => _heroVisible = nextVisible);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final currentMonthStats = _currentMonthSummary(state.items, now);
    final activeItems = state.items
        .where((item) => item.status != 'disposed')
        .toList();
    final categoryBreakdown = _categoryValues(activeItems);
    final configuredColors = _distinctConfiguredCategoryColors(
      state.categories,
    );

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              title: '物语',
              subtitle: '${_formatChineseDate(now)} · 家庭资产全景',
              actions: [
                IconAction(
                  icon: LucideIcons.search,
                  onPressed: () => widget.onNavigate(1),
                  tooltip: '搜索',
                ),
                const SizedBox(width: 8),
                IconAction(
                  icon: LucideIcons.bell,
                  onPressed: () => _alerts(context),
                  badge: state.hasAnyAlert,
                  tooltip: '提醒',
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: pagePadding,
            sliver: SliverList.list(
              children: [
                StaggeredEntry(
                  index: 0,
                  child: _AssetHero(
                    totalValue: state.totalValue,
                    activeCount: state.activeCount,
                    dailyCost: state.totalDailyCost,
                    currentMonthAmount: currentMonthStats.amount,
                    currentMonthCount: currentMonthStats.itemCount,
                    categoryBreakdown: categoryBreakdown,
                    configuredColors: configuredColors,
                    heroMotionEnabled: state.heroMotionEnabled,
                    isHeroVisible: _heroVisible,
                    scrollProgressListenable: _scrollParallax,
                    onOpenAnalytics: state.items.isEmpty
                        ? null
                        : () => _showFullAnalytics(
                            context,
                            state.items,
                            state.categories,
                          ),
                    onScan: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SmartEntryScreen(initialMode: EntryMode.barcode),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StaggeredEntry(
                  index: 1,
                  child: ShadCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SmartEntryScreen(initialMode: EntryMode.ai),
                      ),
                    ),
                    child: Row(
                      children: [
                        const TintedIcon(icon: LucideIcons.sparkles),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI 拍照录入',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '多模态识别物品与药品，自动填充表单',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: context.colors.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.items.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  StaggeredEntry(
                    index: 2,
                    child: _AnalyticsCard(
                      items: state.items,
                      categoriesMeta: state.categories,
                      configuredColors: configuredColors,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                StaggeredEntry(
                  index: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MedicationBoard(state: state),
                      if (state.expiringMedicines.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _ExpiryAlert(
                          name: state.expiringMedicines.first.name,
                          days: state.expiringMedicines.first.daysUntilExpiry,
                          location: state.expiringMedicines.first.locationPath,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                StaggeredEntry(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionTitle(
                        '在役资产精选',
                        trailing: TextButton(
                          onPressed: () => widget.onNavigate(1),
                          child: Text('查看全部 ${state.items.length} >'),
                        ),
                      ),
                      if (state.items.isEmpty)
                        EmptyState(
                          title: '资产库还是空的',
                          description: '从第一件物品开始建立你的本地资产档案',
                          action: FilledButton.icon(
                            onPressed: () => widget.onNavigate(1),
                            icon: const Icon(LucideIcons.plus, size: 18),
                            label: const Text('添加第一件物品'),
                          ),
                        )
                      else
                        ...state.items
                            .take(4)
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: _HomeItemTile(item: item),
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _alerts(BuildContext context) {
    final state = AppScope.of(context);
    showAssetlySheet(
      context,
      ListenableBuilder(
        listenable: state,
        builder: (sheetContext, _) {
          final amber = adaptiveForegroundColor(
            sheetContext,
            const Color(0xFFD97706),
          );
          final hasAny = state.hasAnyAlert;
          return ListView(
            padding: sheetPadding,
            shrinkWrap: true,
            children: [
              const SheetHeader(
                title: '提醒与预警',
                subtitle: '漏服补提醒、药品临期/低库存、物品保质期与质保集中在这里',
              ),
              if (!hasAny)
                const EmptyState(
                  icon: LucideIcons.bellOff,
                  title: '目前没有提醒',
                  description: '临期药品、低库存、漏服提醒与物品保质期/质保预警会显示在这里',
                ),
              if (state.missedDoses.isNotEmpty) ...[
                SectionTitle(
                  '漏服补提醒',
                  subtitle: '${state.missedDoses.length} 项服药时间已过',
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showMissedDoseSheet(context, controller: state);
                    },
                    child: const Text('集中处理 >'),
                  ),
                ),
                ...state.missedDoses.map(
                  (dose) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: TintedIcon(
                      icon: LucideIcons.alarmClockOff,
                      color: amber,
                      size: 38,
                      iconSize: 18,
                      radius: AppCorner.sm,
                    ),
                    title: Text('${dose.medicine.name} · ${dose.slotTime}'),
                    subtitle: Text(
                      '${dose.overdueLabel} · 剩余 ${dose.medicine.remainingQuantity.toStringAsFixed(0)} ${dose.medicine.unit}',
                    ),
                    trailing: FilledButton(
                      onPressed: () async {
                        await state.takeDose(
                          dose.medicine,
                          slotTime: dose.slotTime,
                        );
                        if (context.mounted) {
                          showTopNotice(
                            context,
                            '${dose.medicine.name}（${dose.slotTime}）已补服打卡',
                          );
                        }
                      },
                      style: AppButtonStyles.compactFilled,
                      child: const Text('补服'),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (state.expiringMedicines.isNotEmpty) ...[
                SectionTitle(
                  '药品临期与过期',
                  subtitle: '${state.expiringMedicines.length} 种药品需关注',
                ),
                ...state.expiringMedicines.map((m) {
                  final expired = m.daysUntilExpiry < 0;
                  final statusColor = expired
                      ? Theme.of(sheetContext).colorScheme.error
                      : const Color(0xFFD97706);
                  final expiryText = expired
                      ? '已过期 ${m.daysUntilExpiry.abs()} 天'
                      : (m.daysUntilExpiry == 0
                            ? '今日到期'
                            : '${m.daysUntilExpiry} 天后到期');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: TintedIcon(
                      icon: expired
                          ? LucideIcons.alertOctagon
                          : LucideIcons.alertTriangle,
                      color: statusColor,
                      size: 38,
                      iconSize: 18,
                      radius: AppCorner.sm,
                    ),
                    title: Text(m.name),
                    subtitle: Text(
                      '$expiryText · 剩余 ${m.remainingQuantity.toStringAsFixed(0)} ${m.unit}',
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
              if (state.lowStockMedicines.isNotEmpty) ...[
                SectionTitle(
                  '在服药品低库存',
                  subtitle: '${state.lowStockMedicines.length} 种药品余量偏低',
                ),
                ...state.lowStockMedicines.map(
                  (m) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: TintedIcon(
                      icon: LucideIcons.packageMinus,
                      color: amber,
                      size: 38,
                      iconSize: 18,
                      radius: AppCorner.sm,
                    ),
                    title: Text(m.name),
                    subtitle: Text(
                      '仅剩 ${m.remainingQuantity.toStringAsFixed(0)} ${m.unit}，建议及时补货',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (state.expiringShelfLifeItems.isNotEmpty) ...[
                SectionTitle(
                  '物品保质期预警',
                  subtitle: '${state.expiringShelfLifeItems.length} 件物品临期或已过期',
                ),
                ...state.expiringShelfLifeItems.map((item) {
                  final days = item.daysUntilShelfLifeExpiry;
                  final expired = days < 0;
                  final statusColor = expired
                      ? Theme.of(sheetContext).colorScheme.error
                      : const Color(0xFFD97706);
                  final text = expired
                      ? '已过期 ${days.abs()} 天'
                      : (days == 0 ? '今日过期' : '$days 天后过保质期');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: TintedIcon(
                      icon: LucideIcons.calendarClock,
                      color: statusColor,
                      size: 38,
                      iconSize: 18,
                      radius: AppCorner.sm,
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      '$text${item.locationPath.isEmpty ? '' : ' · ${item.locationPath}'}',
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
              if (state.expiringWarrantyItems.isNotEmpty) ...[
                SectionTitle(
                  '物品保修期预警',
                  subtitle: '${state.expiringWarrantyItems.length} 件物品即将过保',
                ),
                ...state.expiringWarrantyItems.map((item) {
                  final days = item.daysUntilWarrantyExpiry;
                  final expired = days < 0;
                  final statusColor = expired
                      ? Theme.of(sheetContext).colorScheme.error
                      : const Color(0xFFD97706);
                  final text = expired
                      ? '已过保 ${days.abs()} 天'
                      : (days == 0 ? '今日过保' : '$days 天后过保');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: TintedIcon(
                      icon: LucideIcons.shieldAlert,
                      color: statusColor,
                      size: 38,
                      iconSize: 18,
                      radius: AppCorner.sm,
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      '$text · 质保至 ${item.warrantyExpiry}',
                    ),
                  );
                }),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AssetHero extends StatefulWidget {
  const _AssetHero({
    required this.totalValue,
    required this.activeCount,
    required this.dailyCost,
    required this.currentMonthAmount,
    required this.currentMonthCount,
    required this.categoryBreakdown,
    required this.configuredColors,
    required this.heroMotionEnabled,
    required this.isHeroVisible,
    required this.scrollProgressListenable,
    required this.onScan,
    this.onOpenAnalytics,
  });

  final double totalValue;
  final int activeCount;
  final double dailyCost;
  final double currentMonthAmount;
  final int currentMonthCount;
  final Map<String, double> categoryBreakdown;
  final Map<String, Color> configuredColors;
  final bool heroMotionEnabled;
  final bool isHeroVisible;
  final ValueListenable<double> scrollProgressListenable;
  final VoidCallback onScan;
  final VoidCallback? onOpenAnalytics;

  @override
  State<_AssetHero> createState() => _AssetHeroState();
}

class _AssetHeroState extends State<_AssetHero> {
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(
    const Offset(0.5, 0.5),
  );

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  void _updatePointer(PointerEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.isEmpty) return;
    final local = box.globalToLocal(event.position);
    _pointer.value = Offset(
      (local.dx / box.size.width).clamp(0.0, 1.0),
      (local.dy / box.size.height).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;
    final borderTint = adaptiveForegroundColor(context, accent);
    final showRibbon =
        widget.totalValue > 0 && widget.categoryBreakdown.isNotEmpty;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _updatePointer,
      onPointerMove: _updatePointer,
      child: ShadCard(
        padding: EdgeInsets.zero,
        clip: true,
        elevated: true,
        borderColor: borderTint.withValues(alpha: context.isDark ? .26 : .20),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppCorner.lg),
                child: HeroSilkBackdrop(
                  accent: accent,
                  cardColor: context.colors.card,
                  isDark: context.isDark,
                  enabled: widget.heroMotionEnabled,
                  isVisible: widget.isHeroVisible,
                  pointerListenable: _pointer,
                  scrollProgressListenable: widget.scrollProgressListenable,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '家庭资产总值',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: .6,
                        ),
                      ),
                      const SizedBox(width: 7),
                      const _LocalPrivacyBadge(),
                      const Spacer(),
                      AppBadge('在役中 ${widget.activeCount} 件', color: accent),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: AnimatedMoney(
                          value: widget.totalValue,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _ScanOrb(
                        onTap: widget.onScan,
                        motionEnabled:
                            widget.heroMotionEnabled && widget.isHeroVisible,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Flexible(
                        child: _HeroStat(
                          label: '日均消耗',
                          value: '¥${widget.dailyCost.toStringAsFixed(1)} / 天',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 24,
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                        color: context.colors.border.withValues(alpha: .8),
                      ),
                      Flexible(
                        child: _HeroStat(
                          label: '本月新增',
                          value: widget.currentMonthCount == 0
                              ? '¥0 · 0 件'
                              : '${formatCompactYuan(widget.currentMonthAmount)} · ${widget.currentMonthCount} 件',
                        ),
                      ),
                    ],
                  ),
                  if (showRibbon) ...[
                    const SizedBox(height: 14),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: context.colors.border.withValues(
                        alpha: context.isDark ? .65 : .75,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _PortfolioCategoryRibbon(
                      total: widget.totalValue,
                      categories: widget.categoryBreakdown,
                      configuredColors: widget.configuredColors,
                      onTap: widget.onOpenAnalytics,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalPrivacyBadge extends StatelessWidget {
  const _LocalPrivacyBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
    decoration: ShapeDecoration(
      color: context.colors.muted.withValues(alpha: context.isDark ? .76 : .82),
      shape: AppShape.all(
        AppCorner.full,
        border: context.colors.border.withValues(alpha: .65),
        width: .5,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.lock, size: 10, color: context.colors.mutedForeground),
        const SizedBox(width: 3),
        Text(
          '本机存储',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: context.colors.mutedForeground,
          ),
        ),
      ],
    ),
  );
}

class _PortfolioCategoryRibbon extends StatelessWidget {
  const _PortfolioCategoryRibbon({
    required this.total,
    required this.categories,
    required this.configuredColors,
    this.onTap,
  });

  final double total;
  final Map<String, double> categories;
  final Map<String, Color> configuredColors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final entries = categories.entries.where((e) => e.value > 0).toList();
    if (entries.isEmpty || total <= 0) return const SizedBox.shrink();

    // Keep up to 4 top categories and fold the tail into "其他" for visual clarity.
    final segments = <MapEntry<String, double>>[];
    if (entries.length <= 4) {
      segments.addAll(entries);
    } else {
      segments.addAll(entries.take(3));
      final rest = entries
          .skip(3)
          .fold<double>(0, (sum, entry) => sum + entry.value);
      segments.add(MapEntry('其他', rest));
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 7.5,
          child: Row(
            children: [
              for (var i = 0; i < segments.length; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Expanded(
                  flex: math.max(
                    4,
                    ((segments[i].value / total) * 1000).round(),
                  ),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: _categoryColor(
                        context,
                        segments[i].key,
                        i,
                        configuredColors: configuredColors,
                      ),
                      shape: AppShape.pill,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < math.min(3, segments.length); i++)
                    _CategoryLegendPill(
                      color: _categoryColor(
                        context,
                        segments[i].key,
                        i,
                        configuredColors: configuredColors,
                      ),
                      label: segments[i].key,
                      percent: ((segments[i].value / total) * 100).round(),
                    ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                LucideIcons.chevronRight,
                size: 15,
                color: context.colors.mutedForeground,
              ),
          ],
        ),
      ],
    );

    if (onTap == null) return content;
    return ElasticPress(
      maxGrowth: 4,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class _CategoryLegendPill extends StatelessWidget {
  const _CategoryLegendPill({
    required this.color,
    required this.label,
    required this.percent,
  });

  final Color color;
  final String label;
  final int percent;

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
      Text(
        '$label $percent%',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 3),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          maxLines: 1,
          softWrap: false,
          style: Theme.of(context).textTheme.labelLarge?.merge(_tabularStyle),
        ),
      ),
    ],
  );
}

class _ScanOrb extends StatefulWidget {
  const _ScanOrb({required this.onTap, required this.motionEnabled});
  final VoidCallback onTap;
  final bool motionEnabled;

  @override
  State<_ScanOrb> createState() => _ScanOrbState();
}

class _ScanOrbState extends State<_ScanOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );
  late final AppLifecycleListener _lifecycle;
  bool _lifecycleActive = true;
  bool _disableAnimations = false;
  bool _tickerModeEnabled = true;

  bool get _isLiveAppBinding => WidgetsBinding.instance is WidgetsFlutterBinding;

  bool get _shouldPulse =>
      widget.motionEnabled &&
      _lifecycleActive &&
      !_disableAnimations &&
      _tickerModeEnabled &&
      _isLiveAppBinding;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _setLifecycleActive(true),
      onShow: () => _setLifecycleActive(true),
      onInactive: () => _setLifecycleActive(false),
      onPause: () => _setLifecycleActive(false),
      onHide: () => _setLifecycleActive(false),
    );
  }

  void _setLifecycleActive(bool active) {
    if (_lifecycleActive == active) return;
    _lifecycleActive = active;
    _syncPulse();
  }

  void _syncPulse() {
    if (_shouldPulse) {
      if (!_pulse.isAnimating) {
        _pulse.repeat(reverse: true);
      }
    } else if (_pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    _tickerModeEnabled = TickerMode.valuesOf(context).enabled;
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _ScanOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motionEnabled != widget.motionEnabled) {
      _syncPulse();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElasticPress(
          maxGrowth: 6,
          child: GestureDetector(
            onTap: widget.onTap,
            child: SizedBox(
              width: 68,
              height: 68,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) {
                        final breath = Curves.easeInOutSine.transform(
                          _pulse.value,
                        );
                        final ringScale = _shouldPulse
                            ? 0.96 + breath * 0.16
                            : 1.0;
                        final ringAlpha = _shouldPulse
                            ? (context.isDark ? 0.14 : 0.10) + breath * 0.14
                            : (context.isDark ? 0.16 : 0.12);
                        return Transform.scale(
                          scale: ringScale,
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primary.withValues(alpha: ringAlpha),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primary,
                          Color.lerp(primary, Colors.black, .18)!,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withValues(alpha: .35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      LucideIcons.scanLine,
                      size: 25,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '扫码录入',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _HomeItemTile extends StatelessWidget {
  const _HomeItemTile({required this.item});
  final AssetItem item;

  @override
  Widget build(BuildContext context) {
    final badgeColor = switch (item.status) {
      'idle' => const Color(0xFFD97706),
      'disposed' => context.colors.mutedForeground,
      _ => context.colors.accent,
    };
    return ShadCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: context.colors.muted,
              shape: AppShape.all(AppCorner.md),
            ),
            child: ItemIconArt(item.icon, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    if (item.locationPath.isNotEmpty) item.locationPath,
                    '服役 ${item.daysInService} 天',
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppBadge(
                '¥ ${item.dailyCost.toStringAsFixed(1)} / 天',
                color: badgeColor,
              ),
              const SizedBox(height: 5),
              Text(
                '原价 ¥${NumberFormat('#,##0').format(item.purchasePrice)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedicationBoard extends StatelessWidget {
  const _MedicationBoard({required this.state});
  final AppController state;

  @override
  Widget build(BuildContext context) {
    final pending = state.takingMedicines
        .where((m) => !state.wasTakenToday(m))
        .length;
    final missedCount = state.missedDoses.length;
    final amber = adaptiveForegroundColor(context, const Color(0xFFD97706));
    return ShadCard(
      borderColor: missedCount > 0
          ? amber.withValues(alpha: context.isDark ? .42 : .35)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(
                icon: missedCount > 0
                    ? LucideIcons.alarmClockOff
                    : LucideIcons.pill,
                color: missedCount > 0 ? amber : null,
                size: 36,
                iconSize: 18,
                radius: AppCorner.sm,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '今日服药看板',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (missedCount > 0)
                GestureDetector(
                  onTap: () => showMissedDoseSheet(context, controller: state),
                  child: AppBadge(
                    '漏服 $missedCount 项',
                    icon: LucideIcons.alertCircle,
                    color: amber,
                  ),
                )
              else
                AppBadge(
                  '待服 $pending 项',
                  color: pending == 0
                      ? context.colors.accent
                      : const Color(0xFFD97706),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (state.takingMedicines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                '暂无进行中的用药计划，可前往药箱添加。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            ...state.takingMedicines.take(2).map((m) {
              final missed = state.missedDosesFor(m);
              final isOverdue = missed.isNotEmpty;
              final nextSlot = state.nextSlotFor(m);
              final displaySlot =
                  nextSlot?.slotTime ??
                  (m.slots.isEmpty ? '--:--' : m.slots.first);
              final done = state.wasTakenToday(m);
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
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
                            m.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(
                            isOverdue
                                ? missed.first.overdueLabel
                                : (m.dosageInstructions.isEmpty
                                      ? '未填写服用说明'
                                      : m.dosageInstructions),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: isOverdue ? amber : null,
                                  fontWeight: isOverdue
                                      ? FontWeight.w600
                                      : null,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CheckButton(
                      done: done,
                      label: isOverdue ? '补服' : '打卡',
                      onPressed: () async {
                        await state.takeDose(m, slotTime: nextSlot?.slotTime);
                        if (context.mounted) {
                          showTopNotice(
                            context,
                            isOverdue
                                ? '${m.name}（$displaySlot）已完成补服打卡，库存已同步更新'
                                : '${m.name} 已完成今日打卡，库存已同步更新',
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.done,
    required this.onPressed,
    this.label = '打卡',
  });
  final bool done;
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => ElasticPress(
    maxGrowth: 5,
    enabled: !done,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: done ? null : onPressed,
      child: AnimatedContainer(
        key: ValueKey(Theme.of(context).brightness),
        duration: TickerMode.valuesOf(context).enabled
            ? const Duration(milliseconds: 260)
            : Duration.zero,
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minWidth: 56, minHeight: 32),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: ShapeDecoration(
          color: done ? context.colors.muted : context.colors.primary,
          shape: AppShape.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) ...[
              Icon(
                LucideIcons.check,
                size: 13,
                color: context.colors.mutedForeground,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              done ? '已打卡' : label,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: done
                    ? context.colors.mutedForeground
                    : context.colors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.items,
    required this.categoriesMeta,
    required this.configuredColors,
  });
  final List<AssetItem> items;
  final List<Category> categoriesMeta;
  final Map<String, Color> configuredColors;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = _monthlyPurchases(
      items,
      from: DateTime(now.year, now.month - 5),
    );
    final currentMonth = months.lastOrNull;
    final activeItems = items
        .where((item) => item.status != 'disposed')
        .toList();
    final total = activeItems.fold<double>(
      0,
      (sum, item) => sum + item.purchasePrice,
    );
    final categories = _categoryValues(activeItems);
    final leadingCategory = categories.entries.firstOrNull;
    final leadingPercent = total <= 0 || leadingCategory == null
        ? 0.0
        : leadingCategory.value / total;
    final leadingColor = leadingCategory == null
        ? adaptiveForegroundColor(context, context.colors.accent)
        : _categoryColor(
            context,
            leadingCategory.key,
            0,
            configuredColors: configuredColors,
          );

    return ShadCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TintedIcon(
                icon: LucideIcons.areaChart,
                size: 36,
                iconSize: 18,
                radius: AppCorner.sm,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '数据统计与趋势',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () =>
                    _showFullAnalytics(context, items, categoriesMeta),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('近 6 个月'),
                    SizedBox(width: 2),
                    Icon(LucideIcons.chevronRight, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('本月新增资产金额', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '¥ ${NumberFormat('#,##0.00').format(currentMonth?.amount ?? 0)}',
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.merge(_tabularStyle),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${currentMonth?.itemCount ?? 0} 件',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.merge(_tabularStyle),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(height: 124, child: _PurchaseTrendChart(months: months)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppCorner.full),
            child: LinearProgressIndicator(
              value: leadingPercent,
              minHeight: 7,
              backgroundColor: context.colors.muted,
              color: leadingColor,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                leadingCategory == null
                    ? '暂无分类数据'
                    : '${leadingCategory.key} ${(leadingPercent * 100).round()}%',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.merge(_tabularStyle),
              ),
              Text(
                '总资产 ${formatCompactYuan(total)}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.merge(_tabularStyle),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PurchaseTrendChart extends StatelessWidget {
  const _PurchaseTrendChart({required this.months});
  final List<_MonthlyPurchase> months;

  @override
  Widget build(BuildContext context) {
    final lineColor = adaptiveForegroundColor(context, context.colors.accent);
    final maxAmount = months.fold<double>(0, (value, month) {
      return month.amount > value ? month.amount : value;
    });
    final chartMax = maxAmount <= 0 ? 1.0 : maxAmount * 1.18;
    final spots = [
      for (var index = 0; index < months.length; index++)
        FlSpot(index.toDouble(), months[index].amount),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (months.length - 1).clamp(1, double.infinity).toDouble(),
          minY: 0,
          maxY: chartMax,
          clipData: const FlClipData.none(),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: chartMax / 3,
            getDrawingHorizontalLine: (_) => FlLine(
              color: context.colors.border.withValues(alpha: .55),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  if (value != index || index < 0 || index >= months.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: 8,
                    child: Text(
                      '${months[index].month.month}月',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchSpotThreshold: 22,
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              tooltipBorderRadius: BorderRadius.circular(AppCorner.md),
              getTooltipColor: (_) => Theme.of(context).colorScheme.onSurface,
              getTooltipItems: (spots) => spots.map((spot) {
                final month = months[spot.x.round()];
                return LineTooltipItem(
                  '${month.month.year}年${month.month.month}月\n¥${NumberFormat('#,##0.00').format(month.amount)} · ${month.itemCount} 件',
                  TextStyle(
                    color: Theme.of(context).colorScheme.surface,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: .32,
              preventCurveOverShooting: true,
              barWidth: 2.6,
              color: lineColor,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                  radius: spot.x == months.length - 1 ? 3.8 : 2.6,
                  color: lineColor,
                  strokeWidth: 2,
                  strokeColor: context.colors.card,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: context.isDark ? .26 : .28),
                    lineColor.withValues(alpha: .01),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: TickerMode.valuesOf(context).enabled
            ? const Duration(milliseconds: 420)
            : Duration.zero,
        curve: Curves.easeOutCubic,
      ),
    );
  }
}

class _MonthlyPurchase {
  const _MonthlyPurchase({
    required this.month,
    required this.amount,
    required this.itemCount,
  });

  final DateTime month;
  final double amount;
  final int itemCount;
}

_MonthlyPurchase _currentMonthSummary(List<AssetItem> items, DateTime now) {
  var amount = 0.0;
  var count = 0;
  for (final item in items) {
    final purchaseDate = DateTime.tryParse(item.purchaseDate);
    if (purchaseDate != null &&
        purchaseDate.year == now.year &&
        purchaseDate.month == now.month) {
      count++;
      amount += item.purchasePrice;
    }
  }
  return _MonthlyPurchase(
    month: DateTime(now.year, now.month),
    amount: amount,
    itemCount: count,
  );
}

String _formatChineseDate(DateTime date) {
  const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
  return '${date.year}年${date.month}月${date.day}日 ${weekdays[date.weekday - 1]}';
}

List<_MonthlyPurchase> _monthlyPurchases(
  List<AssetItem> items, {
  DateTime? from,
}) {
  final now = DateTime.now();
  final datedItems = items
      .map((item) => DateTime.tryParse(item.purchaseDate))
      .whereType<DateTime>()
      .where((date) => !date.isAfter(now))
      .toList();
  final earliest =
      from ??
      (datedItems.isEmpty
          ? now
          : datedItems.reduce((a, b) => a.isBefore(b) ? a : b));
  var cursor = DateTime(earliest.year, earliest.month);
  final lastMonth = DateTime(now.year, now.month);
  final result = <_MonthlyPurchase>[];

  while (!cursor.isAfter(lastMonth)) {
    final nextMonth = DateTime(cursor.year, cursor.month + 1);
    var amount = 0.0;
    var itemCount = 0;

    for (final item in items) {
      final purchaseDate = DateTime.tryParse(item.purchaseDate);
      if (purchaseDate != null &&
          purchaseDate.year == cursor.year &&
          purchaseDate.month == cursor.month) {
        itemCount++;
        amount += item.purchasePrice;
      }
    }

    result.add(
      _MonthlyPurchase(month: cursor, amount: amount, itemCount: itemCount),
    );
    cursor = nextMonth;
  }
  return result;
}

Map<String, double> _categoryValues(List<AssetItem> items) {
  final values = <String, double>{};
  for (final item in items) {
    final category = item.categoryName.trim().isEmpty
        ? '未分类'
        : item.categoryName;
    values.update(
      category,
      (value) => value + item.purchasePrice,
      ifAbsent: () => item.purchasePrice,
    );
  }
  final entries = values.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(entries);
}

Future<void> _showFullAnalytics(
  BuildContext context,
  List<AssetItem> items, [
  List<Category> categoriesMeta = const [],
]) async {
  final months = _monthlyPurchases(items);
  final activeItems = items.where((item) => item.status != 'disposed').toList();
  final total = activeItems.fold<double>(
    0,
    (sum, item) => sum + item.purchasePrice,
  );
  final currentMonth = months.lastOrNull;
  final categories = _categoryValues(activeItems);
  final configuredColors = _distinctConfiguredCategoryColors(categoriesMeta);
  final categoryList = categories.entries.toList();
  final range = months.isEmpty
      ? '暂无月份记录'
      : '${months.first.month.year}年${months.first.month.month}月至今';

  await showAssetlySheet<void>(
    context,
    ListView(
      key: UniqueKey(),
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, edgeFadeExtent, 16, 28),
      children: [
        SheetHeader(title: '完整数据统计', subtitle: '$range · 数据来自本机物品记录'),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: '在役资产',
                value: '${activeItems.length} 件',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: '资产原值',
                value: formatCompactYuan(total),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: '本月新增',
                value: formatCompactYuan(currentMonth?.amount ?? 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionTitle('分类占比', subtitle: '按当前在役资产原值计算'),
        if (categoryList.isEmpty)
          Text('暂无分类数据', style: Theme.of(context).textTheme.bodySmall)
        else
          ...List.generate(categoryList.length, (i) {
            final entry = categoryList[i];
            final percent = total <= 0 ? 0.0 : entry.value / total;
            final barColor = _categoryColor(
              context,
              entry.key,
              i,
              configuredColors: configuredColors,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: barColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.key)),
                      Text(
                        '¥${NumberFormat('#,##0').format(entry.value)} · ${(percent * 100).round()}%',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.merge(_tabularStyle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppCorner.full),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 7,
                      backgroundColor: context.colors.muted,
                      color: barColor,
                    ),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 12),
        _MonthlyHistorySection(months: months.reversed.toList()),
      ],
    ),
  );
}

sealed class _MonthRowItem {}

class _SingleMonthRow extends _MonthRowItem {
  _SingleMonthRow(this.month);
  final _MonthlyPurchase month;
}

class _CollapsedZeroRun extends _MonthRowItem {
  _CollapsedZeroRun(this.months);
  final List<_MonthlyPurchase> months;
}

class _MonthlyHistorySection extends StatefulWidget {
  const _MonthlyHistorySection({required this.months});
  final List<_MonthlyPurchase> months;

  @override
  State<_MonthlyHistorySection> createState() => _MonthlyHistorySectionState();
}

class _MonthlyHistorySectionState extends State<_MonthlyHistorySection> {
  bool _showAllMonths = false;

  List<_MonthRowItem> _buildRows() {
    if (_showAllMonths) {
      return widget.months.map(_SingleMonthRow.new).toList();
    }
    final rows = <_MonthRowItem>[];
    var i = 0;
    while (i < widget.months.length) {
      final m = widget.months[i];
      // Always keep the latest month (index 0) and any month with purchases.
      if (i == 0 || m.itemCount > 0 || m.amount > 0) {
        rows.add(_SingleMonthRow(m));
        i++;
        continue;
      }
      // Group consecutive zero-spend months.
      final run = <_MonthlyPurchase>[];
      while (i < widget.months.length &&
          widget.months[i].itemCount == 0 &&
          widget.months[i].amount == 0) {
        run.add(widget.months[i]);
        i++;
      }
      if (run.length >= 2) {
        rows.add(_CollapsedZeroRun(run));
      } else {
        rows.add(_SingleMonthRow(run.first));
      }
    }
    return rows;
  }

  bool get _hasCollapsibleRuns {
    var consecutiveZeros = 0;
    for (var i = 1; i < widget.months.length; i++) {
      final m = widget.months[i];
      if (m.itemCount == 0 && m.amount == 0) {
        consecutiveZeros++;
        if (consecutiveZeros >= 2) return true;
      } else {
        consecutiveZeros = 0;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _buildRows();
    final hasRuns = _hasCollapsibleRuns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          '全部月份',
          subtitle: '按购买日期归属月份，每件物品只统计一次',
          trailing: hasRuns
              ? TextButton(
                  onPressed: () =>
                      setState(() => _showAllMonths = !_showAllMonths),
                  child: Text(_showAllMonths ? '折叠空月' : '展开全部'),
                )
              : null,
        ),
        for (final row in rows)
          switch (row) {
            _SingleMonthRow(:final month) => _buildMonthTile(context, month),
            _CollapsedZeroRun(:final months) => _buildCollapsedRun(
              context,
              months,
            ),
          },
      ],
    );
  }

  Widget _buildMonthTile(BuildContext context, _MonthlyPurchase month) =>
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: context.colors.muted,
            shape: AppShape.all(AppCorner.sm),
          ),
          child: Text(
            '${month.month.month}月',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.merge(_tabularStyle),
          ),
        ),
        title: Text('${month.month.year}年${month.month.month}月'),
        subtitle: Text('${month.itemCount} 件新增物品'),
        trailing: Text(
          '¥${NumberFormat('#,##0.00').format(month.amount)}',
          style: Theme.of(context).textTheme.labelLarge?.merge(_tabularStyle),
        ),
      );

  Widget _buildCollapsedRun(
    BuildContext context,
    List<_MonthlyPurchase> run,
  ) {
    final newest = run.first.month;
    final oldest = run.last.month;
    final rangeLabel = oldest.year == newest.year
        ? '${oldest.year}年${oldest.month}月 – ${newest.month}月'
        : '${oldest.year}年${oldest.month}月 – ${newest.year}年${newest.month}月';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => setState(() => _showAllMonths = true),
        borderRadius: BorderRadius.circular(AppCorner.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: ShapeDecoration(
            color: context.colors.muted.withValues(alpha: .7),
            shape: AppShape.all(
              AppCorner.md,
              border: context.colors.border.withValues(alpha: .6),
            ),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.chevronsUpDown,
                size: 16,
                color: context.colors.mutedForeground,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rangeLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.colors.mutedForeground,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      '连续 ${run.length} 个月无新增购入',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '点击展开',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpiryAlert extends StatelessWidget {
  const _ExpiryAlert({
    required this.name,
    required this.days,
    required this.location,
  });
  final String name, location;
  final int days;

  @override
  Widget build(BuildContext context) {
    final expired = days < 0;
    final rawTone = expired
        ? Theme.of(context).colorScheme.error
        : const Color(0xFFD97706);
    final tone = adaptiveForegroundColor(context, rawTone);
    final headline = expired
        ? '已过期提醒：$name 已过期 ${days.abs()} 天'
        : (days == 0 ? '临期提醒：$name 今日到期' : '临期提醒：$name 剩余 $days 天到期');

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: ShapeDecoration(
        color: tone.withValues(alpha: context.isDark ? .15 : .08),
        shape: AppShape.all(AppCorner.md, border: tone.withValues(alpha: .28)),
      ),
      child: Row(
        children: [
          Icon(
            expired ? LucideIcons.alertOctagon : LucideIcons.alertTriangle,
            color: tone,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: tone,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '存放空间：$location',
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
