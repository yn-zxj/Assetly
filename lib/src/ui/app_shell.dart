import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../state/app_controller.dart';
import '../theme/assetly_theme.dart';
import 'screens/home_screen.dart';
import 'screens/items_screen.dart';
import 'screens/pharmacy_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/spaces_screen.dart';
import 'widgets/common.dart';
import 'widgets/missed_dose_sheet.dart';
import 'widgets/update_dialog.dart';

class _DockItem {
  const _DockItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

const _dockItems = [
  _DockItem(LucideIcons.home, '首页'),
  _DockItem(LucideIcons.package, '物品'),
  _DockItem(LucideIcons.pill, '药箱'),
  _DockItem(LucideIcons.layers, '空间'),
  _DockItem(LucideIcons.settings, '设置'),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});
  final AppController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  int index = 0;
  bool updateCheckStarted = false;
  bool _showingMissedSheet = false;
  late final AppLifecycleListener _lifecycle;
  late final AnimationController _tabFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: 1,
  );
  late final CurvedAnimation _tabOpacity = CurvedAnimation(
    parent: _tabFade,
    curve: Curves.easeInOut,
  );
  late final pages = [
    HomeScreen(onNavigate: (i) => _select(i)),
    const ItemsScreen(),
    const PharmacyScreen(),
    const SpacesScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () async {
        await widget.controller.consumePendingNativeDoses();
        await widget.controller.refreshTodayMedicationState();
        await widget.controller.syncAllReminders();
        unawaited(widget.controller.syncCloudPush());
        await _maybePromptMissedDoses();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _runStartupPrompts());
  }

  Future<void> _runStartupPrompts() async {
    await _maybePromptMissedDoses();
    await _checkForUpdates();
  }

  Future<void> _maybePromptMissedDoses() async {
    if (!mounted || _showingMissedSheet) return;
    if (widget.controller.unpromptedMissedDoses.isEmpty) return;
    _showingMissedSheet = true;
    try {
      await showMissedDoseSheet(context, controller: widget.controller);
    } finally {
      _showingMissedSheet = false;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _tabOpacity.dispose();
    _tabFade.dispose();
    super.dispose();
  }

  void _select(int value) {
    if (value == index) return;
    setState(() => index = value);
    // Start most of the way in: a fade from zero leaves the new tab nearly
    // invisible for the first frames, which reads as a tap that did nothing.
    _tabFade.forward(from: .55);
  }

  Future<void> _checkForUpdates() async {
    if (updateCheckStarted) return;
    updateCheckStarted = true;
    final release = await widget.controller.checkForUpdates();
    if (!mounted || release == null) return;
    await showAppUpdateDialog(
      context,
      release: release,
      currentVersion: widget.controller.appVersion,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && index != 0) _select(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Row(
            children: [
              if (wide) _SideDock(index: index, onSelect: _select),
              Expanded(
                child: FadeTransition(
                  opacity: _tabOpacity,
                  child: IndexedStack(
                    index: index,
                    children: [
                      TickerMode(enabled: index == 0, child: pages[0]),
                      for (var i = 1; i < pages.length; i++) pages[i],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : _FloatingDock(index: index, onSelect: _select),
      ),
    );
  }
}

class _FloatingDock extends StatelessWidget {
  const _FloatingDock({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, bottom + 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppCorner.full),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: context.isDark ? .45 : .1),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppCorner.full),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: context.colors.card.withValues(
                  alpha: context.isDark ? .82 : .84,
                ),
                borderRadius: BorderRadius.circular(AppCorner.full),
                border: Border.all(
                  color: context.colors.border.withValues(alpha: .8),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Container's horizontal padding (6) already insets constraints.
                  // Dividing full constraints.maxWidth evenly matches Row's Expanded slots.
                  final slot = constraints.maxWidth / _dockItems.length;
                  const horizontalInset = 2.0;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                        left: index * slot + horizontalInset,
                        width: slot - horizontalInset * 2,
                        top: 7,
                        bottom: 7,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: context.colors.primary.withValues(
                              alpha: context.isDark ? .2 : .1,
                            ),
                            shape: AppShape.pill,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < _dockItems.length; i++)
                            Expanded(
                              child: _DockButton(
                                item: _dockItems[i],
                                selected: i == index,
                                onTap: () => onSelect(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _DockItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.primary
        : context.colors.mutedForeground;
    return ElasticPress(
      maxGrowth: 7,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                child: Icon(item.icon, size: 20, color: color),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: TextStyle(
                  fontSize: 10,
                  height: 1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
                child: Text(item.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideDock extends StatelessWidget {
  const _SideDock({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;
        final compact = maxHeight < 440;
        final outerTop = compact ? 8.0 : 12.0;
        final outerBottom = math.max(
          compact ? 8.0 : 12.0,
          bottomInset + (compact ? 4.0 : 8.0),
        );
        final innerVertical = compact ? 6.0 : 14.0;
        final railWidth = compact ? 70.0 : 78.0;
        final contentMinHeight = math.max(
          0.0,
          maxHeight - outerTop - outerBottom - innerVertical * 2,
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(12, outerTop, 4, outerBottom),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: context.colors.card,
              shape: AppShape.all(AppCorner.xl, border: context.colors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppCorner.xl),
              child: SizedBox(
                width: railWidth,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    vertical: innerVertical,
                    horizontal: 4,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: contentMinHeight),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: compact
                          ? MainAxisAlignment.spaceEvenly
                          : MainAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _dockItems.length; i++) ...[
                          if (!compact && i > 0) const SizedBox(height: 8),
                          _SideDockButton(
                            item: _dockItems[i],
                            selected: i == index,
                            compact: compact,
                            onTap: () => onSelect(i),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SideDockButton extends StatelessWidget {
  const _SideDockButton({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final _DockItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected
        ? context.colors.onContainer
        : context.colors.mutedForeground;
    final labelColor = selected
        ? context.scheme.onSurface
        : context.colors.mutedForeground;

    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: ElasticPress(
          maxGrowth: 5,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: compact ? 3 : 4,
                  horizontal: 2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: compact ? 50 : 56,
                      height: compact ? 28 : 32,
                      decoration: ShapeDecoration(
                        color: selected
                            ? context.colors.container
                            : Colors.transparent,
                        shape: AppShape.pill,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        item.icon,
                        size: compact ? 19 : 22,
                        color: iconColor,
                      ),
                    ),
                    SizedBox(height: compact ? 2 : 4),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: compact ? 11 : 11.5,
                        height: 1.15,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: labelColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
