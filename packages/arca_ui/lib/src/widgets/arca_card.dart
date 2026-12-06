import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

/// Surface card for clinical records, vitals summaries, and settings groups.
///
/// Uses [ArcaTheme.of(context)] for system-adaptive light/dark surfaces,
/// [ArcaRadii.md] soft-modern corners, and [ChromaticBounce] ambient radiosity.
class const ArcaCard({
  required final Widget child,
  super.key,
  final EdgeInsetsGeometry padding = const EdgeInsets.all(ArcaSpacing.md),
  final Color? backgroundColor,
  final Color? borderColor,
  final BorderRadiusGeometry? borderRadius,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
  final VoidCallback? onTap,
  final String? semanticsLabel,
}) extends StatefulWidget {
  @override
  State<ArcaCard> createState() => _ArcaCardState();
}

class _ArcaCardState extends State<ArcaCard> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final baseBg = widget.backgroundColor ?? colors.surface;
    final effectiveBg = _isPressed && widget.onTap != null ? colors.surfaceElevated : baseBg;
    final effectiveBorder =
        widget.borderColor ??
        (_isFocused
            ? colors.primary
            : (_isHovered || _isPressed) && widget.onTap != null
            ? colors.border
            : colors.borderSubtle);
    final effectiveRadius = widget.borderRadius ?? ArcaRadii.md;

    final isInteractive = widget.onTap != null;
    final reflectivityDelta = !isInteractive
        ? 0.0
        : _isPressed
        ? 0.10
        : _isHovered
        ? 0.05
        : 0.0;
    final rimDelta = !isInteractive
        ? 0.0
        : _isPressed
        ? 0.16
        : _isHovered
        ? 0.08
        : 0.0;
    final baseMaterial =
        widget.material ?? ChromaticBounceTheme.maybeOf(context)?.material ?? ArcaSurfaceMaterial.chromeBar;
    final activeMaterial = baseMaterial.copyWith(
      reflectivity: (baseMaterial.reflectivity + reflectivityDelta).clamp(0.0, 1.0),
      rimIntensity: (baseMaterial.rimIntensity + rimDelta).clamp(0.0, 1.0),
    );

    final cardContent = ChromaticBounce(
      material: activeMaterial,
      mode: widget.bounceMode ?? ChromaticBounceTheme.maybeOf(context)?.mode ?? .combined,
      borderRadius: effectiveRadius,
      baseColor: effectiveBg,
      borderColor: effectiveBorder,
      borderWidth: _isFocused
          ? 1.5
          : widget.borderColor != null
          ? 1.0
          : 0.0,
      padding: widget.padding,
      child: widget.child,
    );

    if (widget.onTap == null) {
      return cardContent;
    }

    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (hovered) => setState(() => _isHovered = hovered),
        onShowFocusHighlight: (focused) => setState(() => _isFocused = focused),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(.enter): ActivateIntent(),
          SingleActivator(.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap?.call(),
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          behavior: .opaque,
          child: AnimatedScale(
            scale: _isPressed ? ArcaUIControls.resolveScale(0.99) : 1.0,
            duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
            curve: Curves.easeOut,
            child: cardContent,
          ),
        ),
      ),
    );
  }
}
