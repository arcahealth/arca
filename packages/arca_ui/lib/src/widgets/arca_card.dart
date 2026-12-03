import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Surface card for clinical records, vitals summaries, and settings groups.
///
/// Uses [ArcaTheme.of(context)] for system-adaptive light/dark surfaces,
/// [ArcaRadii.md] soft-modern corners, and clean 1px hairline borders.
class const ArcaCard({
  required final Widget child,
  super.key,
  final EdgeInsetsGeometry padding = const EdgeInsets.all(ArcaSpacing.md),
  final Color? backgroundColor,
  final Color? borderColor,
  final BorderRadiusGeometry? borderRadius,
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

    final cardContent = AnimatedContainer(
      duration: ArcaUIControls.resolveDuration(
        const Duration(milliseconds: 120),
        context,
      ),
      curve: Curves.easeOut,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: effectiveBorder,
          width: _isFocused ? 1.5 : 1.0,
        ),
      ),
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
            scale: _isPressed ? ArcaUIControls.resolveScale(0.99, context) : 1.0,
            duration: ArcaUIControls.resolveDuration(
              const Duration(milliseconds: 100),
              context,
            ),
            curve: Curves.easeOut,
            child: cardContent,
          ),
        ),
      ),
    );
  }
}
