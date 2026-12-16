import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../theme/assetly_theme.dart';
import '../screens/icon_picker_screen.dart';
import 'elastic_press.dart';
import 'item_icon.dart';

export 'elastic_press.dart';
export 'item_icon.dart';

const edgeFadeExtent = 12.0;
const pagePadding = EdgeInsets.fromLTRB(16, edgeFadeExtent, 16, 40);
const sheetPadding = EdgeInsets.fromLTRB(16, edgeFadeExtent, 16, 24);
const _topNoticePageOffset = 10.0;

/// Formats a CNY figure using Chinese compact units (`¥5.24万` instead of `¥52.4K`).
String formatCompactYuan(num amount, {bool spaced = false}) {
  final prefix = spaced ? '¥ ' : '¥';
  final formatted = NumberFormat.compact(locale: 'zh_CN').format(amount);
  return '$prefix$formatted';
}

/// Adapts an accent or semantic foreground color for WCAG AA (>= 4.5:1)
/// legibility on dark card surfaces (`#151518` / `#1C1C22`).
Color adaptiveForegroundColor(BuildContext context, Color color) {
  if (!context.isDark) return color;
  if (color.toARGB32() == context.colors.accent.toARGB32()) {
    return Theme.of(context).colorScheme.primary;
  }
  if (color.computeLuminance() >= 0.40) return color;
  final hsl = HSLColor.fromColor(color);
  final sat = hsl.saturation > 0.88 ? 0.88 : hsl.saturation;
  final lifted = hsl
      .withSaturation(sat)
      .withLightness(hsl.lightness < 0.74 ? 0.74 : hsl.lightness)
      .toColor();
  if (lifted.computeLuminance() < 0.40) {
    return hsl.withSaturation(sat).withLightness(0.80).toColor();
  }
  return lifted;
}

OverlayEntry? _activeTopNotice;

/// Semantic tone for [showTopNotice].
enum TopNoticeTone { success, info, warning, error }

TopNoticeTone _inferTopNoticeTone(String message) {
  const errorHints = ['失败', '无法', '出错', '异常', '无效', '不可', '错误', '未找到', '超出'];
  for (final hint in errorHints) {
    if (message.contains(hint)) return TopNoticeTone.error;
  }
  const warningHints = [
    '请填写',
    '请选择',
    '请先',
    '请输入',
    '未开启',
    '未获得',
    '尚未',
    '注意',
    '至少',
    '不能',
    '已存在',
    '重复',
  ];
  for (final hint in warningHints) {
    if (message.contains(hint)) return TopNoticeTone.warning;
  }
  const successHints = [
    '已完成',
    '已保存',
    '已同步',
    '已更新',
    '已复制',
    '已删除',
    '已添加',
    '已开启',
    '已创建',
    '已就绪',
    '已重置',
    '已清空',
    '导入完成',
    '操作完成',
    '打卡',
    '成功',
  ];
  for (final hint in successHints) {
    if (message.contains(hint)) return TopNoticeTone.success;
  }
  return TopNoticeTone.info;
}

/// Shows transient frosted-glass feedback right below the status bar with a
/// semantic icon badge, a bottom countdown progress hairline, and swipe-up
/// dismissal. A new notice replaces the previous one so actions never stack.
void showTopNotice(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 3),
  TopNoticeTone? tone,
}) {
  _activeTopNotice?.remove();
  _activeTopNotice = null;

  final resolvedTone = tone ?? _inferTopNoticeTone(message);
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) {
      // Read from the root overlay. Contexts inside AppShell's SafeArea report
      // zero top padding, which would otherwise place this over the status bar.
      final safeTop = MediaQuery.paddingOf(overlayContext).top;
      return Positioned(
        key: const ValueKey('top-notice'),
        top: safeTop + _topNoticePageOffset,
        left: 16,
        right: 16,
        child: Align(
          alignment: Alignment.topCenter,
          child: _TopNoticeCard(
            key: UniqueKey(),
            message: message,
            tone: resolvedTone,
            duration: duration,
            onDismissed: () {
              if (!identical(_activeTopNotice, entry)) return;
              entry.remove();
              _activeTopNotice = null;
            },
          ),
        ),
      );
    },
  );
  _activeTopNotice = entry;
  overlay.insert(entry);
}

class _TopNoticeCard extends StatefulWidget {
  const _TopNoticeCard({
    super.key,
    required this.message,
    required this.tone,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final TopNoticeTone tone;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_TopNoticeCard> createState() => _TopNoticeCardState();
}

class _TopNoticeCardState extends State<_TopNoticeCard>
    with TickerProviderStateMixin {
  late final AnimationController _visibilityController;
  late final AnimationController _countdownController;
  double _dragOffsetY = 0;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _visibilityController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 180),
    )..forward();

    _countdownController = AnimationController(
      vsync: this,
      duration: widget.duration,
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _dismiss();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _visibilityController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _countdownController.stop();
    _visibilityController.reverse().whenComplete(() {
      if (mounted) widget.onDismissed();
    });
  }

  void _handleDragStart(DragStartDetails _) {
    if (_dismissing) return;
    _countdownController.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_dismissing) return;
    final next = _dragOffsetY + details.delta.dy;
    setState(() {
      // Allow free upward swipe, gentle resistance downward.
      _dragOffsetY = next < 0 ? next.clamp(-72.0, 0.0) : next.clamp(0.0, 8.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dismissing) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_dragOffsetY < -22 || velocity < -240) {
      _dismiss();
    } else {
      setState(() => _dragOffsetY = 0);
      if (_countdownController.status != AnimationStatus.completed) {
        _countdownController.forward();
      }
    }
  }

  ({IconData icon, Color accent, Color badgeBg, Color iconColor}) _palette(
    BuildContext context,
  ) {
    final isDark = context.isDark;
    final primary = Theme.of(context).colorScheme.primary;
    switch (widget.tone) {
      case TopNoticeTone.success:
        return (
          icon: LucideIcons.check,
          accent: isDark ? const Color(0xFF34D399) : const Color(0xFF10B981),
          badgeBg: isDark
              ? const Color(0xFF10B981).withValues(alpha: 0.20)
              : const Color(0xFFD1FAE5),
          iconColor: isDark
              ? const Color(0xFF34D399)
              : const Color(0xFF059669),
        );
      case TopNoticeTone.info:
        final fg = adaptiveForegroundColor(context, primary);
        return (
          icon: LucideIcons.info,
          accent: fg,
          badgeBg: fg.withValues(alpha: isDark ? 0.20 : 0.14),
          iconColor: fg,
        );
      case TopNoticeTone.warning:
        return (
          icon: LucideIcons.alertTriangle,
          accent: isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B),
          badgeBg: isDark
              ? const Color(0xFFF59E0B).withValues(alpha: 0.20)
              : const Color(0xFFFEF3C7),
          iconColor: isDark
              ? const Color(0xFFFBBF24)
              : const Color(0xFFD97706),
        );
      case TopNoticeTone.error:
        return (
          icon: LucideIcons.xCircle,
          accent: isDark ? const Color(0xFFF87171) : const Color(0xFFEF4444),
          badgeBg: isDark
              ? const Color(0xFFEF4444).withValues(alpha: 0.20)
              : const Color(0xFFFEE2E2),
          iconColor: isDark
              ? const Color(0xFFF87171)
              : const Color(0xFFDC2626),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final palette = _palette(context);
    final surfaceColor = isDark
        ? const Color(0xFF1E2026).withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.88);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : palette.accent.withValues(alpha: 0.20);
    final textColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final shape = AppShape.all(AppCorner.lg);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      child: AnimatedBuilder(
        animation: _visibilityController,
        builder: (context, child) {
          final curve = _dismissing
              ? Curves.easeInCubic.transform(_visibilityController.value)
              : Curves.easeOutCubic.transform(_visibilityController.value);
          return Opacity(
            opacity: curve.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -14 * (1 - curve) + _dragOffsetY),
              child: Transform.scale(
                scale: 0.96 + 0.04 * curve,
                child: child,
              ),
            ),
          );
        },
        child: Semantics(
          liveRegion: true,
          label: widget.message,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: shape,
                shadows: isDark
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.48),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.11),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: ClipPath.shape(
                shape: shape,
                child: Material(
                  type: MaterialType.transparency,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: surfaceColor,
                                shape: AppShape.all(
                                  AppCorner.lg,
                                  border: borderColor,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 14, 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: palette.badgeBg,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                palette.icon,
                                size: 13.5,
                                color: palette.iconColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                widget.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 2.5,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            key: const ValueKey('top-notice-countdown'),
                            painter: _TopNoticeCountdownPainter(
                              animation: _countdownController,
                              color: palette.accent,
                              trackColor: palette.accent.withValues(
                                alpha: isDark ? 0.16 : 0.12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopNoticeCountdownPainter extends CustomPainter {
  _TopNoticeCountdownPainter({
    required this.animation,
    required this.color,
    required this.trackColor,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.fill;
    canvas.drawRect(Offset.zero & size, trackPaint);

    final remaining = (1.0 - animation.value).clamp(0.0, 1.0);
    final width = size.width * remaining;
    if (width <= 0) return;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        0,
        0,
        width,
        size.height,
        topRight: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      ),
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_TopNoticeCountdownPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.animation != animation;
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, edgeFadeExtent, 16, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        ...actions,
      ],
    ),
  );
}

/// Fades and lifts its child in once, offset in time by [index], so a page's
/// sections land one after another instead of all at once.
class StaggeredEntry extends StatelessWidget {
  const StaggeredEntry({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Interval(
        (index * .08).clamp(0.0, .44),
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A group of settings rows under a label that sits outside the card, as
/// FlClash groups its tools: thin line icon, quiet label, then a white card
/// whose rows are split by hairlines inset to the text.
class SettingSection extends StatelessWidget {
  const SettingSection({
    super.key,
    required this.icon,
    required this.label,
    required this.children,
  });

  final IconData icon;
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const _SettingDivider());
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
          child: Row(
            children: [
              Icon(icon, size: 16, color: context.colors.mutedForeground),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .1,
                    color: context.colors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ),
        Material(
          color: context.colors.card,
          shape: AppShape.all(
            AppCorner.xxl,
            border: context.isDark ? context.colors.border : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
      ],
    );
  }
}

class _SettingDivider extends StatelessWidget {
  const _SettingDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: 50,
    endIndent: 16,
    color: context.colors.border.withValues(alpha: .8),
  );
}

/// One row of a [SettingSection]: line icon, bold label, optional caption and
/// a chevron or caller-supplied control on the right. Pressing it swells with
/// [ElasticPress] instead of throwing a ripple.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.chevron = false,
  });

  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 15),
            ] else if (icon != null) ...[
              Icon(
                icon,
                size: 19,
                color: context.isDark
                    ? context.colors.mutedForeground
                    : context.scheme.onSurface.withValues(alpha: .78),
              ),
              const SizedBox(width: 15),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null || chevron) const SizedBox(width: 10),
            ?trailing,
            if (chevron)
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: context.colors.mutedForeground,
              ),
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return ElasticPress(
      maxGrowth: 5,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

/// The FlClash style app bar used by every pushed detail page: a circular
/// back button whose hit area fills the whole leading slot.
PreferredSizeWidget subPageAppBar(
  BuildContext context, {
  required String title,
  List<Widget>? actions,
}) {
  void back() => Navigator.maybePop(context);
  return AppBar(
    leadingWidth: 70,
    titleSpacing: 0,
    title: Text(
      title,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
    ),
    actions: actions,
    leading: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: back,
      child: SizedBox(
        width: 70,
        height: kToolbarHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 14),
            child: ElasticPress(
              maxGrowth: 4,
              child: Material(
                color: context.colors.card,
                shape: AppShape.circle,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: back,
                  customBorder: const CircleBorder(),
                  child: SizedBox.square(
                    dimension: 42,
                    child: Icon(
                      LucideIcons.arrowLeft,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A pushed detail page with the shared app bar and a scrolling body.
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    required this.title,
    required this.children,
    this.actions,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.background,
    appBar: subPageAppBar(context, title: title, actions: actions),
    body: ListView(
      padding: pagePadding,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: children,
    ),
  );
}

/// A big page title with a quiet caption, the way FlClash opens a tab.
class BigPageHeader extends StatelessWidget {
  const BigPageHeader({super.key, required this.title, this.caption});

  final String title;
  final String? caption;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 6, 16, 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 3),
          Text(caption!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    ),
  );
}

class IconAction extends StatelessWidget {
  const IconAction({
    super.key,
    required this.icon,
    required this.onPressed,
    this.badge = false,
    this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool badge;
  final String? tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      clipBehavior: Clip.none,
      children: [
        ElasticPress(
          maxGrowth: 6,
          child: Material(
            color: context.colors.muted,
            shape: AppShape.circle,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  icon,
                  size: 20,
                  color: color ?? Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        if (badge)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.background, width: 2),
              ),
            ),
          ),
      ],
    );
    return tooltip == null
        ? content
        : Tooltip(message: tooltip!, child: content);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing, this.subtitle});

  final String title;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 6, left: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              if (subtitle != null)
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The app's base surface: continuous corners, hairline border and an optional
/// tonal gradient. Pressing it compresses the card slightly.
class ShadCard extends StatelessWidget {
  const ShadCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.gradient,
    this.borderColor,
    this.elevated = false,
    this.clip = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? borderColor;
  final bool elevated;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final shape = AppShape.all(
      AppCorner.lg,
      border: borderColor ?? context.colors.border,
    );
    final content = Padding(padding: padding, child: child);
    final pressable = ElasticPress(
      enabled: onTap != null,
      maxGrowth: 8,
      child: Material(
        color: gradient == null ? (color ?? context.colors.card) : null,
        shape: shape,
        clipBehavior: clip ? Clip.antiAlias : Clip.none,
        child: Ink(
          decoration: gradient == null
              ? null
              : ShapeDecoration(gradient: gradient, shape: shape),
          child: onTap == null
              ? content
              : InkWell(
                  onTap: onTap,
                  splashColor: context.colors.accent.withValues(alpha: .06),
                  highlightColor: context.colors.accent.withValues(alpha: .03),
                  child: content,
                ),
        ),
      ),
    );
    if (!elevated) return pressable;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(AppCorner.lg),
        ),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? .35 : .05),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: pressable,
    );
  }
}

class AppBadge extends StatelessWidget {
  const AppBadge(this.label, {super.key, this.color, this.icon});

  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = color == null
        ? Theme.of(context).colorScheme.onSurface
        : adaptiveForegroundColor(context, color!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: ShapeDecoration(
        color: c.withValues(alpha: context.isDark ? .16 : .09),
        shape: context.isDark
            ? AppShape.all(
                AppCorner.full,
                border: c.withValues(alpha: .20),
                width: .6,
              )
            : AppShape.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: c),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -.1,
              color: c,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.valueColor,
  });

  final String label, value;
  final String? caption;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final adaptedColor = valueColor == null
        ? null
        : adaptiveForegroundColor(context, valueColor!);
    return ShadCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: adaptedColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(caption!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Divider(height: 1, thickness: 1, color: context.colors.border),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = LucideIcons.packageOpen,
    this.action,
  });

  final String title, description;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
    child: Column(
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            shape: AppShape.all(AppCorner.xxl),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                adaptiveForegroundColor(
                  context,
                  context.colors.accent,
                ).withValues(alpha: .16),
                context.colors.muted,
              ],
            ),
          ),
          child: Icon(
            icon,
            size: 30,
            color: adaptiveForegroundColor(context, context.colors.accent),
          ),
        ),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(
          description,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (action != null) ...[const SizedBox(height: 18), action!],
      ],
    ),
  );
}

Future<T?> showAssetlySheet<T>(
  BuildContext context,
  Widget child, {
  double maxHeight = .9,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: context.colors.card,
  barrierColor: Colors.black.withValues(alpha: .42),
  sheetAnimationStyle: const AnimationStyle(
    duration: Duration(milliseconds: 340),
    reverseDuration: Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  ),
  builder: (context) => SizedBox(
    width: double.infinity,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * maxHeight,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      ),
    ),
  ),
);

class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    ),
  );
}

class SelectOption<T> {
  const SelectOption(this.value, this.label, {this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

class PillFilterOption<T> {
  const PillFilterOption(this.value, this.label);
  final T value;
  final String label;
}

/// Keeps a short fade at both edges of each scroll viewport.
class AssetlyScrollBehavior extends MaterialScrollBehavior {
  const AssetlyScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // The text editor lays out glyphs right up to the viewport edges.
    if (context.findAncestorWidgetOfExactType<EditableText>() != null) {
      return child;
    }
    return ScrollEdgeFade(
      axis: axisDirectionToAxis(details.direction),
      child: child,
    );
  }
}

class ScrollEdgeFade extends StatelessWidget {
  const ScrollEdgeFade({super.key, required this.axis, required this.child});

  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final vertical = axis == Axis.vertical;
    final start = vertical ? Alignment.topCenter : Alignment.centerLeft;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final size = vertical ? bounds.height : bounds.width;
        final stop = (edgeFadeExtent / size).clamp(0.0, .45);
        return LinearGradient(
          begin: start,
          end: -start,
          colors: const [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0, stop, 1 - stop, 1],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}

class PillFilterBar<T> extends StatelessWidget {
  const PillFilterBar({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.height = 34,
    this.padding = EdgeInsets.zero,
  });

  final List<PillFilterOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: padding.add(
        const EdgeInsets.symmetric(horizontal: edgeFadeExtent),
      ),
      itemCount: options.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final option = options[index];
        final selected = option.value == value;
        final brightness = Theme.of(context).brightness;
        final animate = TickerMode.valuesOf(context).enabled;
        return ElasticPress(
          maxGrowth: 4,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(option.value),
            child: AnimatedContainer(
              key: ValueKey(brightness),
              duration: animate
                  ? const Duration(milliseconds: 260)
                  : Duration.zero,
              curve: Curves.easeOutCubic,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: ShapeDecoration(
                color: selected ? context.colors.primary : context.colors.muted,
                shape: AppShape.pill,
              ),
              child: AnimatedDefaultTextStyle(
                key: ValueKey(brightness),
                duration: animate
                    ? const Duration(milliseconds: 200)
                    : Duration.zero,
                curve: Curves.easeOut,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.15,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? context.colors.onPrimary
                      : context.colors.mutedForeground,
                ),
                child: Text(option.label),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// A compact shadcn-style select. Options use a bottom sheet instead of the
/// platform dropdown, keeping spacing and touch targets consistent on phones.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = '请选择',
  });

  final String label;
  final T value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final selected = options.where((x) => x.value == value).firstOrNull;
    return InkWell(
      onTap: options.isEmpty ? null : () => _open(context),
      borderRadius: BorderRadius.circular(AppCorner.md),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(LucideIcons.chevronsUpDown, size: 16),
        ),
        child: Row(
          children: [
            if (selected?.icon != null) ...[
              Icon(selected!.icon, size: 17),
              const SizedBox(width: 7),
            ],
            Expanded(
              child: Text(
                selected?.label ?? placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected == null
                      ? context.colors.mutedForeground
                      : Theme.of(context).colorScheme.onSurface,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final result = await showAssetlySheet<T>(
      context,
      ListView(
        padding: sheetPadding,
        shrinkWrap: true,
        children: [
          SheetHeader(title: '选择$label'),
          ...options.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              // Paint ListTile ink inside the scroll viewport's fade.
              child: Material(
                type: MaterialType.transparency,
                child: ListTile(
                  shape: AppShape.all(AppCorner.md),
                  tileColor: option.value == value
                      ? context.colors.primary.withValues(alpha: .08)
                      : null,
                  leading: option.icon == null
                      ? null
                      : Icon(option.icon, size: 19),
                  title: Text(option.label),
                  trailing: option.value == value
                      ? Icon(
                          LucideIcons.check,
                          size: 18,
                          color: context.colors.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(context, option.value),
                ),
              ),
            ),
          ),
        ],
      ),
      maxHeight: .68,
    );
    if (result != null) onChanged(result);
  }
}

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.controller,
    this.firstDate,
    this.lastDate,
    this.required = false,
  });
  final String label;
  final TextEditingController controller;
  final DateTime? firstDate, lastDate;
  final bool required;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    readOnly: true,
    onTap: () async {
      final now = DateTime.now();
      final parsed = DateTime.tryParse(controller.text);
      final min = firstDate ?? DateTime(1970);
      final max = lastDate ?? DateTime(now.year + 30, 12, 31);
      final initial =
          parsed != null && !parsed.isBefore(min) && !parsed.isAfter(max)
          ? parsed
          : now.isBefore(min)
          ? min
          : now.isAfter(max)
          ? max
          : now;
      final selected = await showDatePicker(
        context: context,
        locale: const Locale('zh', 'CN'),
        initialDate: initial,
        firstDate: min,
        lastDate: max,
        helpText: '选择$label',
      );
      if (selected != null) {
        controller.text = DateFormat('yyyy-MM-dd').format(selected);
      }
    },
    decoration: InputDecoration(
      labelText: required ? '$label *' : label,
      hintText: '选择日期',
      prefixIcon: const Icon(LucideIcons.calendarDays, size: 18),
      prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      suffixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 38),
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: '清除日期',
              onPressed: controller.clear,
              icon: const Icon(LucideIcons.x, size: 16),
            ),
    ),
  );
}

/// Opens the full-screen icon library so the picker matches the other
/// FlClash-style detail pages instead of a cramped bottom sheet.
class AssetIconPicker extends StatelessWidget {
  const AssetIconPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.title = '物品图标',
    this.subtitle = '选择便于快速识别的图标',
    this.sheetTitle = '选择物品图标',
  });
  final String value;
  final ValueChanged<String> onChanged;
  final String title, subtitle, sheetTitle;

  @override
  Widget build(BuildContext context) => ElasticPress(
    maxGrowth: 4,
    child: Material(
      color: context.colors.muted,
      shape: AppShape.all(AppCorner.md, border: context.colors.border),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: context.colors.card,
                  shape: AppShape.all(
                    AppCorner.sm,
                    border: context.colors.border,
                  ),
                ),
                child: ItemIconArt(value, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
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
    ),
  );

  Future<void> _open(BuildContext context) async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => IconPickerScreen(title: sheetTitle, selected: value),
      ),
    );
    if (selected != null) onChanged(selected);
  }
}

/// Animates a currency figure on first load and whenever [value] changes,
/// using tabular figures to eliminate horizontal digit jitter.
class AnimatedMoney extends StatefulWidget {
  const AnimatedMoney({
    super.key,
    required this.value,
    this.style,
    this.prefix = '¥ ',
    this.duration = const Duration(milliseconds: 620),
  });

  final double value;
  final TextStyle? style;
  final String prefix;
  final Duration duration;

  @override
  State<AnimatedMoney> createState() => _AnimatedMoneyState();
}

class _AnimatedMoneyState extends State<AnimatedMoney>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation = AlwaysStoppedAnimation(widget.value);
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!disableAnimations && widget.value > 0) {
      _animation = Tween<double>(begin: 0, end: widget.value).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    } else {
      _animation = AlwaysStoppedAnimation(widget.value);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedMoney oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _animation = AlwaysStoppedAnimation(widget.value);
      return;
    }
    _animation = Tween<double>(
      begin: _animation.value,
      end: widget.value,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _measureWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context).style
        .merge(widget.style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final finalText =
        '${widget.prefix}${NumberFormat('#,##0.00').format(widget.value)}';
    final targetWidth = _measureWidth(context, finalText, effectiveStyle);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: targetWidth),
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, _) => Text(
            '${widget.prefix}${NumberFormat('#,##0.00').format(_animation.value)}',
            maxLines: 1,
            softWrap: false,
            style: effectiveStyle,
          ),
        ),
      ),
    );
  }
}

/// Small icon chip used to lead pills and rows with a tonal container.
class TintedIcon extends StatelessWidget {
  const TintedIcon({
    super.key,
    required this.icon,
    this.color,
    this.size = 44,
    this.iconSize = 21,
    this.radius = AppCorner.md,
    this.background,
  });

  final IconData icon;
  final Color? color;
  final double size, iconSize, radius;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final rawTint =
        color ??
        (context.isDark
            ? Theme.of(context).colorScheme.primary
            : context.colors.accent);
    final tint = adaptiveForegroundColor(context, rawTint);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: background ?? tint.withValues(alpha: context.isDark ? .17 : .10),
        shape: AppShape.all(
          radius,
          border: background == null && context.isDark
              ? tint.withValues(alpha: .18)
              : null,
          width: .6,
        ),
      ),
      child: Icon(icon, size: iconSize, color: tint),
    );
  }
}
