import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'arca_button.dart';

/// Tactile, system-adaptive icon-only action button for Arca.
///
/// Requires [semanticsLabel] for screen-reader accessibility and enforces a
/// minimum 48x48 dp touch target.
class const ArcaIconButton({
  required final Widget icon,
  required final String semanticsLabel,
  required final VoidCallback? onPressed,
  super.key,
  final ArcaButtonVariant variant = .secondary,
  final bool showBadge = false,
}) extends StatefulWidget {
  @override
  State<ArcaIconButton> createState() => _ArcaIconButtonState();
}

class _ArcaIconButtonState extends State<ArcaIconButton> {
  bool _isPressed = false;
  bool _isHovered = false;
  bool _isFocused = false;

  bool get _isEnabled => widget.onPressed != null;

  Color _backgroundColor(ArcaColorScheme colors) {
    if (!_isEnabled) {
      return widget.variant == .ghost ? const Color(0x00000000) : colors.surfaceSubtle;
    }
    return switch (widget.variant) {
      .primary => _isPressed || _isHovered ? colors.primaryHover : colors.primary,
      .secondary => (_isPressed || _isHovered) ? colors.surfaceSubtle : colors.surfaceElevated,
      .tonal =>
        (_isPressed || _isHovered)
            ? colors.primary.withValues(
                alpha: colors.brightness == .dark ? 0.24 : 0.16,
              )
            : colors.primarySubtle,
      .ghost => (_isPressed || _isHovered) ? colors.surfaceSubtle : const Color(0x00000000),
      .destructive => _isPressed || _isHovered ? Color.lerp(colors.danger, colors.textPrimary, 0.14)! : colors.danger,
    };
  }

  Color _foregroundColor(ArcaColorScheme colors) {
    if (!_isEnabled) return colors.textMuted;
    return switch (widget.variant) {
      .primary || .destructive => colors.onPrimary,
      .tonal => colors.primary,
      .secondary || .ghost => colors.textPrimary,
    };
  }

  Border? _border(ArcaColorScheme colors) {
    if (_isFocused && _isEnabled) {
      return Border.all(color: colors.primary, width: 2.0);
    }
    return switch (widget.variant) {
      .secondary => Border.all(
        color: _isEnabled && _isHovered ? colors.border : colors.borderSubtle,
        width: 1.0,
      ),
      .tonal => Border.all(
        color: colors.primary.withValues(
          alpha: colors.brightness == .dark ? 0.30 : 0.18,
        ),
        width: 1.0,
      ),
      .primary || .destructive || .ghost => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fgColor = _foregroundColor(colors);

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.semanticsLabel,
      onTap: _isEnabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _isEnabled,
        onShowHoverHighlight: (hovered) => setState(() => _isHovered = hovered),
        onShowFocusHighlight: (focused) => setState(() => _isFocused = focused),
        child: GestureDetector(
          onTap: _isEnabled ? widget.onPressed : null,
          onTapDown: _isEnabled
              ? (_) {
                  ArcaUIControls.lightImpactHaptic();
                  setState(() => _isPressed = true);
                }
              : null,
          onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: () => setState(() => _isPressed = false),
          behavior: .opaque,
          child: AnimatedScale(
            duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
            curve: Curves.easeOutCubic,
            scale: _isEnabled && _isPressed ? ArcaUIControls.resolveScale(0.94) : 1.0,
            child: AnimatedContainer(
              duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
              curve: Curves.easeOutCubic,
              width: 48.0,
              height: 48.0,
              alignment: .center,
              decoration: BoxDecoration(
                color: _backgroundColor(colors),
                borderRadius: ArcaRadii.md,
                border: _border(colors),
              ),
              child: Stack(
                alignment: .center,
                fit: .expand,
                children: [
                  Center(
                    child: IconTheme.merge(
                      data: IconThemeData(color: fgColor, size: 22.0),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          color: fgColor,
                          fontSize: 22.0,
                          height: 1.0,
                          fontWeight: .w500,
                        ),
                        child: widget.icon,
                      ),
                    ),
                  ),
                  if (widget.showBadge)
                    Positioned(
                      top: 9.0,
                      right: 9.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.danger,
                          borderRadius: ArcaRadii.pill,
                          border: Border.all(color: colors.surface, width: 1.5),
                        ),
                        child: const SizedBox(width: 8.0, height: 8.0),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
