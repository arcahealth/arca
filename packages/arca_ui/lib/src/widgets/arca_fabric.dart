import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Distinct GPU-rendered surface material styles for [ArcaFabric].
enum ArcaFabricStyle {
  /// Multi-pole atmospheric silk wash with smooth radial color depth.
  atmospheric,

  /// Curved 3-tone wellness aurora mesh blending warm and cool accents.
  aurora,

  /// Ultra-smooth studio-lit satin ceramic contour with subtle pillowed depth.
  ceramic,

  /// Calm matte center with a soft chromatic corner/edge-lit aura.
  halo,

  /// Interactive pointer-reactive light that follows hover and tap position.
  reactive,
}

/// GPU-rendered, zero-blur surface material for Arca.
///
/// Uses a single cached GLSL [ui.FragmentProgram] (`arca_fabric.frag`) to
/// render [ArcaFabricStyle] variants without offscreen backdrop-blur overhead.
class const ArcaFabric({
  required final Widget child,
  super.key,
  final ArcaFabricStyle style = .atmospheric,
  final BorderRadiusGeometry borderRadius = ArcaRadii.lg,
  final EdgeInsetsGeometry? padding,
  final Color? baseColor,
  final Color? accentColor,
  final Color? secondaryAccentColor,
  final Color? borderColor,
  final double borderWidth = 1.0,
  final List<BoxShadow>? boxShadow,
}) extends StatefulWidget {
  @override
  State<ArcaFabric> createState() => _ArcaFabricState();
}

class _ArcaFabricState extends State<ArcaFabric> with TickerProviderStateMixin {
  static Future<ui.FragmentProgram?>? _programFuture;
  static ui.FragmentProgram? _cachedProgram;

  ui.FragmentProgram? _program = _cachedProgram;
  Offset? _pointerPosition;
  bool _isHovered = false;
  bool _isPressed = false;

  late final AnimationController _strengthController = AnimationController(
    vsync: this,
    duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 180)),
  );

  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 420)),
  );

  @override
  void initState() {
    super.initState();
    if (_program == null) {
      _loadProgram();
    }
  }

  @override
  void dispose() {
    _strengthController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadProgram() async {
    _programFuture ??= ui.FragmentProgram.fromAsset(
      'packages/arca_ui/shaders/arca_fabric.frag',
    ).then<ui.FragmentProgram?>((program) => _cachedProgram = program).catchError((Object _) => null);

    final loaded = await _programFuture;
    if (mounted && loaded != null && _program != loaded) {
      setState(() => _program = loaded);
    }
  }

  void _updateStrengthTarget() {
    final target = _isPressed
        ? 1.0
        : _isHovered
        ? 0.72
        : 0.0;
    if (!ArcaUIControls.motionsEnabled) {
      _strengthController.value = target;
      return;
    }
    _strengthController.animateTo(
      target,
      duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 180)),
      curve: Curves.easeOutCubic,
    );
  }

  void _triggerPulse() {
    if (!ArcaUIControls.motionsEnabled) return;
    _pulseController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final isDark = colors.brightness == .dark;

    final effectiveBase = widget.baseColor ?? (isDark ? colors.surfaceElevated : colors.surface);
    final effectiveAccent =
        widget.accentColor ??
        switch (widget.style) {
          .atmospheric => isDark ? colors.info.withValues(alpha: 0.36) : colors.primarySubtle,
          .aurora => isDark ? const Color(0xFF2D254D) : const Color(0xFFF3DDD1),
          .ceramic => isDark ? colors.border : colors.surfaceSubtle,
          .halo => isDark ? colors.info.withValues(alpha: 0.45) : colors.primarySubtle,
          .reactive =>
            isDark ? colors.info.withValues(alpha: 0.55) : Color.lerp(colors.primarySubtle, colors.info, 0.35)!,
        };
    final effectiveSecondary =
        widget.secondaryAccentColor ?? (isDark ? const Color(0xFF1A342B) : const Color(0xFFDCD6FA));
    final highlightColor = widget.style == .reactive && !isDark
        ? colors.info.withValues(alpha: 0.42)
        : isDark
        ? const Color(0x52FFFFFF)
        : const Color(0xD9FFFFFF);
    final effectiveBorder = widget.borderColor ?? colors.borderSubtle;
    final resolvedRadius = widget.borderRadius.resolve(Directionality.of(context));

    Widget surface = AnimatedBuilder(
      animation: Listenable.merge([_strengthController, _pulseController]),
      builder: (context, child) => CustomPaint(
        painter: _FabricPainter(
          program: _program,
          style: widget.style,
          baseColor: effectiveBase,
          accentColor: effectiveAccent,
          secondaryAccentColor: effectiveSecondary,
          highlightColor: highlightColor,
          pointerPosition: _pointerPosition,
          pointerStrength: _strengthController.value * 1.35,
          cornerRadius: resolvedRadius.topLeft.x,
          pressPulse: Curves.easeOutCubic.transform(_pulseController.value),
        ),
        child: child,
      ),
      child: widget.padding != null ? Padding(padding: widget.padding!, child: widget.child) : widget.child,
    );

    if (widget.style == .reactive) {
      surface = MouseRegion(
        opaque: false,
        onHover: (event) => setState(() {
          _pointerPosition = event.localPosition;
          if (!_isHovered) {
            _isHovered = true;
            _updateStrengthTarget();
          }
        }),
        onExit: (_) => setState(() {
          _isHovered = false;
          _updateStrengthTarget();
        }),
        child: Listener(
          behavior: .translucent,
          onPointerDown: (event) {
            setState(() {
              _pointerPosition = event.localPosition;
              _isPressed = true;
              _updateStrengthTarget();
            });
            _triggerPulse();
          },
          onPointerMove: (event) => setState(() => _pointerPosition = event.localPosition),
          onPointerUp: (_) => setState(() {
            _isPressed = false;
            _updateStrengthTarget();
          }),
          onPointerCancel: (_) => setState(() {
            _isPressed = false;
            _updateStrengthTarget();
          }),
          child: surface,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: widget.boxShadow,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: DecoratedBox(
          position: .foreground,
          decoration: BoxDecoration(
            borderRadius: resolvedRadius,
            border: Border.all(
              color: effectiveBorder,
              width: widget.borderWidth,
            ),
          ),
          child: surface,
        ),
      ),
    );
  }
}

class _FabricPainter extends CustomPainter {
  const _FabricPainter({
    required this.program,
    required this.style,
    required this.baseColor,
    required this.accentColor,
    required this.secondaryAccentColor,
    required this.highlightColor,
    required this.pointerPosition,
    required this.pointerStrength,
    required this.cornerRadius,
    required this.pressPulse,
  });

  final ui.FragmentProgram? program;
  final ArcaFabricStyle style;
  final Color baseColor;
  final Color accentColor;
  final Color secondaryAccentColor;
  final Color highlightColor;
  final Offset? pointerPosition;
  final double pointerStrength;
  final double cornerRadius;
  final double pressPulse;

  double get _modeValue => switch (style) {
    .atmospheric => 0.0,
    .aurora => 1.0,
    .ceramic => 2.0,
    .halo => 3.0,
    .reactive => 4.0,
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final activeProgram = program;
    if (activeProgram == null) {
      final fallbackPaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          [
            baseColor,
            Color.lerp(baseColor, accentColor, 0.35) ?? baseColor,
          ],
        );
      canvas.drawRect(Offset.zero & size, fallbackPaint);
      return;
    }

    final pointer = pointerPosition ?? Offset(size.width * 0.5, size.height * 0.5);

    final shader = activeProgram.fragmentShader()
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, baseColor.r)
      ..setFloat(3, baseColor.g)
      ..setFloat(4, baseColor.b)
      ..setFloat(5, baseColor.a)
      ..setFloat(6, accentColor.r)
      ..setFloat(7, accentColor.g)
      ..setFloat(8, accentColor.b)
      ..setFloat(9, accentColor.a)
      ..setFloat(10, secondaryAccentColor.r)
      ..setFloat(11, secondaryAccentColor.g)
      ..setFloat(12, secondaryAccentColor.b)
      ..setFloat(13, secondaryAccentColor.a)
      ..setFloat(14, highlightColor.r)
      ..setFloat(15, highlightColor.g)
      ..setFloat(16, highlightColor.b)
      ..setFloat(17, highlightColor.a)
      ..setFloat(18, _modeValue)
      ..setFloat(19, pointer.dx)
      ..setFloat(20, pointer.dy)
      ..setFloat(21, pointerStrength)
      ..setFloat(22, cornerRadius)
      ..setFloat(23, pressPulse);

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_FabricPainter oldDelegate) =>
      oldDelegate.program != program ||
      oldDelegate.style != style ||
      oldDelegate.baseColor != baseColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.secondaryAccentColor != secondaryAccentColor ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.pointerPosition != pointerPosition ||
      oldDelegate.pointerStrength != pointerStrength ||
      oldDelegate.cornerRadius != cornerRadius ||
      oldDelegate.pressPulse != pressPulse;
}
