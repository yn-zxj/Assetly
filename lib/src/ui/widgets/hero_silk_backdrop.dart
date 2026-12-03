import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Native Impeller GLSL silk/aurora glass backdrop for the Home asset hero card.
///
/// Rendering is isolated inside a [RepaintBoundary] and driven directly via
/// [CustomPainter]'s repaint listenable (zero per-frame [setState] calls).
/// Automatically pauses its [Ticker] when:
/// - [enabled] is false (user disabled Hero motion in Theme settings)
/// - [isVisible] is false (Hero scrolled out of the viewport)
/// - [TickerMode] is disabled (e.g. switched away from the Home tab)
/// - App lifecycle enters inactive / paused / hidden
/// - [MediaQuery.disableAnimationsOf] is true (reduced-motion accessibility)
///
/// Falls back seamlessly to a rich theme-aware [LinearGradient] while the
/// [ui.FragmentProgram] loads or on GPUs that cannot compile runtime effects.
class HeroSilkBackdrop extends StatefulWidget {
  const HeroSilkBackdrop({
    super.key,
    required this.accent,
    required this.cardColor,
    required this.isDark,
    required this.enabled,
    required this.isVisible,
    this.pointerListenable,
    this.scrollProgressListenable,
  });

  static const shaderAsset = 'shaders/asset_hero_silk.frag';
  static const _staticFrozenTime = 1.35;

  final Color accent;
  final Color cardColor;
  final bool isDark;
  final bool enabled;
  final bool isVisible;
  final ValueListenable<Offset>? pointerListenable;
  final ValueListenable<double>? scrollProgressListenable;

  @override
  State<HeroSilkBackdrop> createState() => _HeroSilkBackdropState();
}

class _HeroSilkBackdropState extends State<HeroSilkBackdrop>
    with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram?>? _programFuture;

  ui.FragmentShader? _shader;
  late final Ticker _ticker;
  late final AppLifecycleListener _lifecycleListener;
  final ValueNotifier<double> _timeNotifier = ValueNotifier<double>(
    HeroSilkBackdrop._staticFrozenTime,
  );
  late Listenable _repaintListenable;
  Duration? _lastElapsed;
  bool _lifecycleActive = true;
  bool _disableAnimations = false;
  bool _tickerModeEnabled = true;

  bool get _isLiveAppBinding => WidgetsBinding.instance is WidgetsFlutterBinding;

  bool get _shouldAnimate =>
      _shader != null &&
      widget.enabled &&
      widget.isVisible &&
      _lifecycleActive &&
      !_disableAnimations &&
      _tickerModeEnabled &&
      _isLiveAppBinding;

  Listenable _buildRepaintListenable() => Listenable.merge([
    _timeNotifier,
    ?widget.pointerListenable,
    ?widget.scrollProgressListenable,
  ]);

  @override
  void initState() {
    super.initState();
    _repaintListenable = _buildRepaintListenable();
    _ticker = createTicker(_onTick);
    _lifecycleListener = AppLifecycleListener(
      onResume: () => _setLifecycleActive(true),
      onShow: () => _setLifecycleActive(true),
      onInactive: () => _setLifecycleActive(false),
      onPause: () => _setLifecycleActive(false),
      onHide: () => _setLifecycleActive(false),
    );
    _loadProgram();
  }

  Future<void> _loadProgram() async {
    _programFuture ??= ui.FragmentProgram.fromAsset(
      HeroSilkBackdrop.shaderAsset,
    ).then<ui.FragmentProgram?>((p) => p, onError: (_) => null);
    final program = await _programFuture;
    if (!mounted) return;
    if (program != null) {
      ui.FragmentShader? shader;
      try {
        shader = program.fragmentShader();
      } catch (_) {
        shader = null;
      }
      if (shader != null && mounted) {
        setState(() => _shader = shader);
        _syncTicker();
      } else {
        shader?.dispose();
      }
    }
  }

  void _setLifecycleActive(bool active) {
    if (_lifecycleActive == active) return;
    _lifecycleActive = active;
    _syncTicker();
  }

  void _onTick(Duration elapsed) {
    final previous = _lastElapsed;
    _lastElapsed = elapsed;
    if (previous == null) return;
    final dtSeconds = (elapsed - previous).inMicroseconds / 1e6;
    // Clamp dt so resuming from background never causes a sudden phase jump.
    final clampedDt = dtSeconds.clamp(0.0, 0.05);
    _timeNotifier.value = (_timeNotifier.value + clampedDt) % 6000.0;
  }

  void _syncTicker() {
    if (_shouldAnimate) {
      if (!_ticker.isActive) {
        _lastElapsed = null;
        _ticker.start();
      }
    } else if (_ticker.isActive) {
      _ticker.stop();
      _lastElapsed = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    _tickerModeEnabled = TickerMode.valuesOf(context).enabled;
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant HeroSilkBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pointerListenable != widget.pointerListenable ||
        oldWidget.scrollProgressListenable != widget.scrollProgressListenable) {
      _repaintListenable = _buildRepaintListenable();
    }
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.isVisible != widget.isVisible) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _ticker.dispose();
    _timeNotifier.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (!widget.enabled || shader == null) {
      return _GradientFallback(
        accent: widget.accent,
        cardColor: widget.cardColor,
        isDark: widget.isDark,
      );
    }

    return RepaintBoundary(
      child: CustomPaint(
        painter: _HeroSilkPainter(
          shader: shader,
          accent: widget.accent,
          cardColor: widget.cardColor,
          isDark: widget.isDark,
          timeListenable: _timeNotifier,
          pointerListenable: widget.pointerListenable,
          scrollProgressListenable: widget.scrollProgressListenable,
          repaint: _repaintListenable,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _HeroSilkPainter extends CustomPainter {
  _HeroSilkPainter({
    required this.shader,
    required this.accent,
    required this.cardColor,
    required this.isDark,
    required this.timeListenable,
    required this.pointerListenable,
    required this.scrollProgressListenable,
    required super.repaint,
  });

  final ui.FragmentShader shader;
  final Color accent;
  final Color cardColor;
  final bool isDark;
  final ValueListenable<double> timeListenable;
  final ValueListenable<Offset>? pointerListenable;
  final ValueListenable<double>? scrollProgressListenable;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final pointer = pointerListenable?.value ?? const Offset(0.5, 0.5);
    final scroll = scrollProgressListenable?.value ?? 0.0;

    // [0..1] uSize
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    // [2] uTime
    shader.setFloat(2, timeListenable.value);
    // [3..5] uAccent
    shader.setFloat(3, accent.r);
    shader.setFloat(4, accent.g);
    shader.setFloat(5, accent.b);
    // [6] uDark
    shader.setFloat(6, isDark ? 1.0 : 0.0);
    // [7..8] uPointer (touch + gentle scroll parallax)
    shader.setFloat(7, pointer.dx.clamp(0.0, 1.0));
    shader.setFloat(8, (pointer.dy + scroll * 0.28).clamp(0.0, 1.0));
    // [9..11] uCardBg
    shader.setFloat(9, cardColor.r);
    shader.setFloat(10, cardColor.g);
    shader.setFloat(11, cardColor.b);

    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _HeroSilkPainter oldDelegate) =>
      oldDelegate.shader != shader ||
      oldDelegate.accent != accent ||
      oldDelegate.cardColor != cardColor ||
      oldDelegate.isDark != isDark ||
      oldDelegate.pointerListenable != pointerListenable ||
      oldDelegate.scrollProgressListenable != scrollProgressListenable;
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback({
    required this.accent,
    required this.cardColor,
    required this.isDark,
  });

  final Color accent;
  final Color cardColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                accent.withValues(alpha: isDark ? .26 : .14),
                cardColor,
              ],
              stops: const [0.0, 0.78],
            ),
          ),
        ),
        Positioned(
          right: -46,
          top: -54,
          child: IgnorePointer(
            child: Container(
              width: 196,
              height: 196,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: isDark ? .22 : .13),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
