import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'arca_button.dart';
import 'chromatic_bounce.dart';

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
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
  final ArcaButtonSize size = .regular,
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

  double get _visualDiameter => switch (widget.size) {
    .compact => 40.0,
    .regular => 48.0,
    .large => 56.0,
  };

  double get _iconSize => switch (widget.size) {
    .compact => 18.0,
    .regular => 22.0,
    .large => 24.0,
  };

  double get _badgeInset => switch (widget.size) {
    .compact => 7.0,
    .regular => 9.0,
    .large => 11.0,
  };

  Color _backgroundColor(ArcaColorScheme colors) {
    if (!_isEnabled) {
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
    if (!_isEnabled) return colors.textMuted;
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
      .bounce => Border.all(
        color: _isEnabled && _isHovered ? colors.border : colors.borderSubtle,
        width: 1.0,
      ),
      .primary || .destructive || .ghost => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fgColor = _foregroundColor(colors);

    final usesBounce =
        (widget.variant == .bounce || widget.variant == .secondary || widget.variant == .tonal) && _isEnabled;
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
    final iconStack = Stack(
      alignment: .center,
      fit: .expand,
      children: [
        Center(
          child: IconTheme.merge(
            data: IconThemeData(color: fgColor, size: _iconSize),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: fgColor,
                fontSize: _iconSize,
                height: 1.0,
                fontWeight: .w500,
              ),
              child: widget.icon,
            ),
          ),
        ),
        if (widget.showBadge)
          Positioned(
            top: _badgeInset,
            right: _badgeInset,
            child: ChromaticEmitter(
              color: colors.danger,
              borderRadius: ArcaRadii.pill,
              falloffRadius: 22.0,
              intensity: 0.9,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.danger,
                  borderRadius: ArcaRadii.pill,
                  border: Border.all(color: colors.surface, width: 1.5),
                ),
                child: const SizedBox(width: 8.0, height: 8.0),
              ),
            ),
          ),
      ],
    );

    final Widget visualCircle = usesBounce
        ? ChromaticBounce(
            material: activeMaterial,
            mode: widget.bounceMode ?? ChromaticBounceTheme.maybeOf(context)?.mode ?? .contained,
            borderRadius: ArcaRadii.pill,
            baseColor: _backgroundColor(colors),
            borderColor: _isFocused ? colors.primary : null,
            borderWidth: _isFocused ? 2.0 : 0.0,
            child: SizedBox(
              width: _visualDiameter,
              height: _visualDiameter,
              child: iconStack,
            ),
          )
        : AnimatedContainer(
            duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
            curve: Curves.easeOutCubic,
            width: _visualDiameter,
            height: _visualDiameter,
            alignment: .center,
            decoration: BoxDecoration(
              color: _backgroundColor(colors),
              borderRadius: ArcaRadii.pill,
              border: _border(colors),
            ),
            child: iconStack,
          );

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
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: AnimatedScale(
                duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 120)),
                curve: Curves.easeOutCubic,
                scale: _isEnabled && _isPressed ? ArcaUIControls.resolveScale(0.94) : 1.0,
                child: visualCircle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
