import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

enum ArcaButtonVariant { primary, secondary, tonal, ghost, destructive, bounce }

enum ArcaButtonSize { compact, regular, large }

/// Tactile, system-adaptive button for Arca.
///
/// Features haptic feedback, keyboard focus ring, loading/success state
/// transitions, and a minimum 48x48 dp hit target.
class const ArcaButton({
  required final String label,
  required final VoidCallback? onPressed,
  super.key,
  final ArcaButtonVariant variant = .primary,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
  final ArcaButtonSize size = .regular,
  final Widget? leadingIcon,
  final Widget? trailingIcon,
  final Widget? icon,
  final bool isExpanded = false,
  final bool trailingBadge = false,
  final Color? trailingBadgeColor,
  final bool isLoading = false,
  final bool isSuccess = false,
  final String? semanticsLabel,
}) extends StatefulWidget {
  @override
  State<ArcaButton> createState() => _ArcaButtonState();
}

class _ArcaButtonState extends State<ArcaButton> {
  bool _isPressed = false;
  bool _isHovered = false;
  bool _isFocused = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading && !widget.isSuccess;

  double get _visualMinHeight => switch (widget.size) {
    .compact => 36.0,
    .regular => 48.0,
    .large => 56.0,
  };

  TextStyle _textStyle(Color fgColor) => switch (widget.size) {
    .compact => ArcaTypography.label.copyWith(
      color: fgColor,
      fontWeight: .w600,
    ),
    .regular => ArcaTypography.button.copyWith(color: fgColor),
    .large => ArcaTypography.button.copyWith(
      color: fgColor,
      fontSize: 16.0,
    ),
  };

  double get _badgeDiameter => switch (widget.size) {
    .compact => 26.0,
    .regular => 32.0,
    .large => 38.0,
  };

  EdgeInsets _padding(bool hasTrailingBadge) {
    final base = switch (widget.size) {
      .compact => const EdgeInsets.symmetric(
        horizontal: ArcaSpacing.md,
        vertical: 6.0,
      ),
      .regular => const EdgeInsets.symmetric(
        horizontal: ArcaSpacing.lg,
        vertical: ArcaSpacing.sm,
      ),
      .large => const EdgeInsets.symmetric(
        horizontal: ArcaSpacing.xl,
        vertical: ArcaSpacing.md,
      ),
    };
    if (!hasTrailingBadge) return base;
    return EdgeInsets.only(
      left: base.left,
      right: ArcaSpacing.xs,
      top: ArcaSpacing.xs,
      bottom: ArcaSpacing.xs,
    );
  }

  Color _backgroundColor(ArcaColorScheme colors) {
    if (widget.isSuccess) return colors.success;
    if (!_isEnabled && !widget.isLoading) {
      return widget.variant == .ghost ? const Color(0x00000000) : colors.surfaceSubtle;
    }
    return switch (widget.variant) {
      .primary => _isPressed || _isHovered ? colors.primaryHover : colors.primary,
      .secondary =>
        (_isPressed || _isHovered)
            ? colors.surfaceSubtle
            : (colors.brightness == .dark ? colors.surfaceElevated : colors.background),
      .tonal =>
        (_isPressed || _isHovered)
            ? colors.primary.withValues(
                alpha: colors.brightness == .dark ? 0.24 : 0.12,
              )
            : colors.primarySubtle,
      .ghost => (_isPressed || _isHovered) ? colors.surfaceSubtle : const Color(0x00000000),
      .destructive => _isPressed || _isHovered ? Color.lerp(colors.danger, colors.textPrimary, 0.14)! : colors.danger,
      .bounce =>
        (_isPressed || _isHovered)
            ? colors.surfaceSubtle
            : (colors.brightness == .dark ? colors.surfaceElevated : colors.background),
    };
  }

  Color _foregroundColor(ArcaColorScheme colors) {
    if (widget.isSuccess) return colors.onPrimary;
    if (!_isEnabled && !widget.isLoading) return colors.textMuted;
    return switch (widget.variant) {
      .primary || .destructive => colors.onPrimary,
      .tonal => colors.primary,
      .secondary || .ghost || .bounce => colors.textPrimary,
    };
  }

  Border? _border(ArcaColorScheme colors) {
    if (_isFocused && _isEnabled) {
      return Border.all(color: colors.primary, width: 2.0);
    }
    return switch (widget.variant) {
      .primary || .destructive => Border.all(
        color: colors.onPrimary.withValues(alpha: 0.14),
        width: 1.0,
      ),
      .tonal => Border.all(
        color: colors.primary.withValues(
          alpha: colors.brightness == .dark ? 0.30 : 0.18,
        ),
        width: 1.0,
      ),
      .secondary => Border.all(
        color: _isEnabled && _isHovered ? colors.border : colors.borderSubtle,
        width: 1.0,
      ),
      .bounce => Border.all(
        color: _isEnabled && _isHovered ? colors.border : colors.borderSubtle,
        width: 1.0,
      ),
      .ghost => null,
    };
  }

  void _handleTapDown(TapDownDetails _) {
    if (!_isEnabled) return;
    ArcaUIControls.lightImpactHaptic();
    setState(() => _isPressed = true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fgColor = _foregroundColor(colors);
    final effectiveLabel = widget.semanticsLabel ?? widget.label;
    final effectiveLeading = widget.leadingIcon;
    final effectiveTrailing = widget.trailingIcon ?? widget.icon;
    final hasTrailingBadge = widget.trailingBadge && effectiveTrailing != null;

    Widget buildTrailing(Widget trailing) {
      final slid = AnimatedSlide(
        duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
        curve: Curves.easeOutCubic,
        offset: _isHovered && ArcaUIControls.motionsEnabled ? const Offset(0.12, 0.0) : Offset.zero,
        child: trailing,
      );
      if (!hasTrailingBadge) return slid;

      final isFilled = widget.variant == .primary || widget.variant == .destructive;
      final badgeBg =
          widget.trailingBadgeColor ?? (isFilled ? colors.onPrimary.withValues(alpha: 0.18) : colors.primary);
      final badgeFg = widget.trailingBadgeColor != null
          ? const Color(0xFFFFFFFF)
          : (isFilled ? fgColor : colors.onPrimary);
      final badgeContainer = Container(
        width: _badgeDiameter,
        height: _badgeDiameter,
        alignment: .center,
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: ArcaRadii.pill,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: badgeFg, size: 16.0),
          child: slid,
        ),
      );
      if (isFilled) return badgeContainer;
      return ChromaticEmitter(
        color: badgeBg,
        borderRadius: ArcaRadii.pill,
        falloffRadius: 34.0,
        enabled: _isEnabled && !widget.isSuccess,
        child: badgeContainer,
      );
    }

    final Widget content;
    if (widget.isLoading) {
      content = _ButtonSpinner(
        key: const ValueKey('loading'),
        color: fgColor,
        size: 18.0,
      );
    } else if (widget.isSuccess) {
      content = Row(
        key: const ValueKey('success'),
        mainAxisSize: widget.isExpanded ? .max : .min,
        mainAxisAlignment: .center,
        children: [
          _CheckMarkIcon(color: fgColor, size: 16.0),
          const SizedBox(width: ArcaSpacing.xs),
          Text(
            widget.label,
            style: _textStyle(fgColor),
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ],
      );
    } else {
      content = IconTheme.merge(
        key: const ValueKey('idle'),
        data: IconThemeData(color: fgColor, size: 18.0),
        child: Row(
          mainAxisSize: widget.isExpanded ? .max : .min,
          mainAxisAlignment: widget.isExpanded && hasTrailingBadge ? .spaceBetween : .center,
          children: [
            if (effectiveLeading != null) ...[
              effectiveLeading,
              const SizedBox(width: ArcaSpacing.xs),
            ],
            Flexible(
              child: Text(
                widget.label,
                style: _textStyle(fgColor),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            if (effectiveTrailing != null) ...[
              const SizedBox(width: ArcaSpacing.sm),
              buildTrailing(effectiveTrailing),
            ],
          ],
        ),
      );
    }

    final usesBounce =
        (widget.variant == .bounce || widget.variant == .secondary || widget.variant == .tonal) &&
        _isEnabled &&
        !widget.isSuccess;
    final baseMaterial =
        widget.material ?? ChromaticBounceTheme.maybeOf(context)?.material ?? ArcaSurfaceMaterial.chromeBar;
    final activeMaterial = baseMaterial.copyWith(
      reflectivity:
          (baseMaterial.reflectivity +
                  (_isPressed
                      ? 0.12
                      : _isHovered
                      ? 0.06
                      : 0.0))
              .clamp(0.0, 1.0),
      rimIntensity:
          (baseMaterial.rimIntensity +
                  (_isPressed
                      ? 0.18
                      : _isHovered
                      ? 0.10
                      : 0.0))
              .clamp(0.0, 1.0),
    );
    final buttonChild = Center(
      widthFactor: widget.isExpanded ? null : 1.0,
      heightFactor: 1.0,
      child: AnimatedSwitcher(
        duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 200)),
        switchInCurve: Curves.easeOutCubic,
        child: content,
      ),
    );

    final Widget pillBody = usesBounce
        ? ChromaticBounce(
            material: activeMaterial,
            mode: widget.bounceMode ?? ChromaticBounceTheme.maybeOf(context)?.mode ?? .contained,
            borderRadius: ArcaRadii.pill,
            baseColor: _backgroundColor(colors),
            borderColor: _isFocused ? colors.primary : null,
            borderWidth: _isFocused ? 2.0 : 0.0,
            child: Container(
              width: widget.isExpanded ? double.infinity : null,
              constraints: BoxConstraints(
                minHeight: _visualMinHeight,
                minWidth: 48.0,
              ),
              padding: _padding(hasTrailingBadge),
              child: buttonChild,
            ),
          )
        : AnimatedContainer(
            duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
            curve: Curves.easeOutCubic,
            width: widget.isExpanded ? double.infinity : null,
            constraints: BoxConstraints(
              minHeight: _visualMinHeight,
              minWidth: 48.0,
            ),
            padding: _padding(hasTrailingBadge),
            decoration: BoxDecoration(
              color: _backgroundColor(colors),
              borderRadius: ArcaRadii.pill,
              border: _border(colors),
            ),
            child: buttonChild,
          );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: effectiveLabel,
      onTap: _isEnabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _isEnabled,
        onShowHoverHighlight: (hovered) => setState(() => _isHovered = hovered),
        onShowFocusHighlight: (focused) => setState(() => _isFocused = focused),
        child: GestureDetector(
          onTap: _isEnabled ? widget.onPressed : null,
          onTapDown: _handleTapDown,
          onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: () => setState(() => _isPressed = false),
          behavior: .opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
            child: Center(
              widthFactor: widget.isExpanded ? null : 1.0,
              heightFactor: 1.0,
              child: AnimatedScale(
                duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
                curve: Curves.easeOutCubic,
                scale: _isEnabled && _isPressed ? ArcaUIControls.resolveScale(0.97) : 1.0,
                child: pillBody,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _CheckMarkIcon({
  required final Color color,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _CheckPainter(color: color),
  );
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = .stroke
      ..strokeWidth = 2.0
      ..strokeCap = .round
      ..strokeJoin = .round;

    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.76)
      ..lineTo(size.width * 0.84, size.height * 0.26);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) => oldDelegate.color != color;
}

class const _ButtonSpinner({
  required final Color color,
  required final double size,
  super.key,
}) extends StatefulWidget {
  @override
  State<_ButtonSpinner> createState() => _ButtonSpinnerState();
}

class _ButtonSpinnerState extends State<_ButtonSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ArcaUIControls.motionsEnabled) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Transform.rotate(
        angle: _controller.value * 2.0 * math.pi,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _SpinnerPainter(color: widget.color),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = .stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = .round;

    paint.color = color.withValues(alpha: 0.2);
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      0.0,
      2.0 * math.pi,
      false,
      paint,
    );

    paint.color = color;
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      0.0,
      1.35 * math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => oldDelegate.color != color;
}
