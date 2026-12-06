import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

/// Descriptor for an action row inside an [ArcaMenu].
class const ArcaMenuItem<T>({
  required final T value,
  required final String label,
  final Widget? leading,
  final Widget? trailing,
  final bool isDestructive = false,
  final bool enabled = true,
  final String? semanticsLabel,
});

/// Soft-modern contextual menu surface for [ArcaMenuItem] choices.
///
/// Enforces a minimum 48 dp row height and adapts to [ArcaTheme.of(context)].
class const ArcaMenu<T>({
  required final List<ArcaMenuItem<T>> items,
  super.key,
  final ValueChanged<T>? onSelected,
  final T? selectedValue,
  final double minWidth = 200.0,
  final double maxWidth = 280.0,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
      child: ChromaticBounce(
        material: material,
        mode: bounceMode,
        borderRadius: ArcaRadii.md,
        baseColor: colors.surfaceElevated,
        borderColor: colors.border,
        borderWidth: 1.0,
        padding: const EdgeInsets.all(1.0),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              for (final item in items)
                _ArcaMenuRow<T>(
                  item: item,
                  selected: selectedValue != null && item.value == selectedValue,
                  onTap: item.enabled && onSelected != null
                      ? () {
                          ArcaUIControls.selectionHaptic();
                          onSelected!(item.value);
                        }
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcaMenuRow<T> extends StatefulWidget {
  const _ArcaMenuRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ArcaMenuItem<T> item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_ArcaMenuRow<T>> createState() => _ArcaMenuRowState<T>();
}

class _ArcaMenuRowState<T> extends State<_ArcaMenuRow<T>> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final item = widget.item;
    final isEnabled = item.enabled && widget.onTap != null;

    final foreground = switch ((isEnabled, item.isDestructive, widget.selected)) {
      (false, _, _) => colors.textMuted,
      (true, true, _) => colors.danger,
      (true, false, true) => colors.primary,
      (true, false, false) => colors.textPrimary,
    };

    final background = switch ((isEnabled, _isPressed || _isHovered || _isFocused, widget.selected)) {
      (true, true, _) => colors.surfaceSubtle,
      (true, false, true) => colors.primarySubtle.withValues(alpha: 0.45),
      _ => colors.surfaceSubtle.withValues(alpha: 0.0),
    };

    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: widget.selected,
      excludeSemantics: true,
      label: item.semanticsLabel ?? item.label,
      child: FocusableActionDetector(
        enabled: isEnabled,
        mouseCursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _isHovered = v),
        onShowFocusHighlight: (v) => setState(() => _isFocused = v),
        shortcuts: const {
          SingleActivator(.enter): ActivateIntent(),
          SingleActivator(.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: .opaque,
          onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: ArcaUIControls.resolveDuration(const Duration(milliseconds: 100)),
            constraints: const BoxConstraints(minHeight: 48.0, minWidth: 48.0),
            padding: const EdgeInsets.symmetric(
              horizontal: ArcaSpacing.md,
              vertical: ArcaSpacing.sm,
            ),
            color: background,
            child: Row(
              mainAxisSize: .min,
              children: [
                if (item.leading != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(color: foreground, size: 18.0),
                    child: item.leading!,
                  ),
                  const SizedBox(width: ArcaSpacing.sm),
                ],
                Expanded(
                  child: Text(
                    item.label,
                    style: ArcaTypography.bodyMedium.copyWith(
                      color: foreground,
                      fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (item.trailing != null) ...[
                  const SizedBox(width: ArcaSpacing.sm),
                  IconTheme.merge(
                    data: IconThemeData(color: foreground, size: 16.0),
                    child: item.trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents an [ArcaMenu] anchored to [anchorRect] or [position] and returns the selected value.
Future<T?> showArcaMenu<T>({
  required BuildContext context,
  required List<ArcaMenuItem<T>> items,
  Rect? anchorRect,
  Offset? position,
  T? selectedValue,
  double minWidth = 200.0,
  double maxWidth = 280.0,
  bool useRootNavigator = false,
  ArcaSurfaceMaterial? material,
  ChromaticBounceMode? bounceMode,
  String? semanticsLabel,
}) {
  final colors = ArcaTheme.of(context);
  final resolvedMaterial = material ?? ChromaticBounceTheme.maybeOf(context)?.material;
  final resolvedBounceMode = bounceMode ?? ChromaticBounceTheme.maybeOf(context)?.mode;
  final resolvedAnchor =
      anchorRect ?? (position != null ? Rect.fromLTWH(position.dx, position.dy, 0.0, 0.0) : Rect.zero);

  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _ArcaMenuRoute<T>(
      colors: colors,
      items: items,
      anchorRect: resolvedAnchor,
      selectedValue: selectedValue,
      minWidth: minWidth,
      maxWidth: maxWidth,
      material: resolvedMaterial,
      bounceMode: resolvedBounceMode,
      semanticsLabel: semanticsLabel,
    ),
  );
}

class _ArcaMenuRoute<T> extends PopupRoute<T> {
  _ArcaMenuRoute({
    required this.colors,
    required this.items,
    required this.anchorRect,
    required this.selectedValue,
    required this.minWidth,
    required this.maxWidth,
    required this.material,
    required this.bounceMode,
    required this.semanticsLabel,
  });

  final ArcaColorScheme colors;
  final List<ArcaMenuItem<T>> items;
  final Rect anchorRect;
  final T? selectedValue;
  final double minWidth;
  final double maxWidth;
  final ArcaSurfaceMaterial? material;
  final ChromaticBounceMode? bounceMode;
  final String? semanticsLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => semanticsLabel ?? 'Dismiss menu';

  @override
  Duration get transitionDuration => ArcaUIControls.resolveDuration(const Duration(milliseconds: 160));

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final padding = MediaQuery.paddingOf(context);
    return ArcaTheme(
      colors: colors,
      child: ChromaticLightScope(
        child: CustomSingleChildLayout(
          delegate: _ArcaMenuLayoutDelegate(
            anchorRect: anchorRect,
            padding: padding,
          ),
          child: ArcaMenu<T>(
            items: items,
            selectedValue: selectedValue,
            minWidth: minWidth,
            maxWidth: maxWidth,
            material: material,
            bounceMode: bounceMode,
            onSelected: (value) => Navigator.of(context).pop(value),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!ArcaUIControls.motionsEnabled) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
        alignment: .topCenter,
        child: child,
      ),
    );
  }
}

class _ArcaMenuLayoutDelegate extends SingleChildLayoutDelegate {
  _ArcaMenuLayoutDelegate({
    required this.anchorRect,
    required this.padding,
  });

  final Rect anchorRect;
  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => BoxConstraints.loose(
    Size(
      (constraints.maxWidth - padding.horizontal - ArcaSpacing.md * 2).clamp(0.0, double.infinity),
      (constraints.maxHeight - padding.vertical - ArcaSpacing.md * 2).clamp(0.0, double.infinity),
    ),
  );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final minX = padding.left + ArcaSpacing.xs;
    final maxX = (size.width - padding.right - ArcaSpacing.xs - childSize.width).clamp(minX, double.infinity);
    final x = anchorRect.left.clamp(minX, maxX);

    final minY = padding.top + ArcaSpacing.xs;
    final maxY = (size.height - padding.bottom - ArcaSpacing.xs - childSize.height).clamp(minY, double.infinity);

    final belowY = anchorRect.bottom + ArcaSpacing.xxs;
    final aboveY = anchorRect.top - childSize.height - ArcaSpacing.xxs;
    final y = (belowY <= maxY ? belowY : (aboveY >= minY ? aboveY : belowY)).clamp(minY, maxY);

    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_ArcaMenuLayoutDelegate oldDelegate) =>
      anchorRect != oldDelegate.anchorRect || padding != oldDelegate.padding;
}
