import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Destination item descriptor for [ArcaNavigationBar].
class const ArcaNavigationItem({
  required final String label,
  required final Widget icon,
  final Widget? activeIcon,
  final String? semanticsLabel,
  final bool showBadge = false,
});

/// Top-level bottom navigation bar for primary Arca destinations.
///
/// Renders pill-highlighted destinations with minimum 48x48 dp touch targets,
/// full accessibility semantics, and bottom safe-area inset handling.
class const ArcaNavigationBar({
  required final List<ArcaNavigationItem> items,
  required final int selectedIndex,
  required final ValueChanged<int> onSelected,
  super.key,
  final Color? backgroundColor,
  final bool showTopDivider = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final colors = ArcaTheme.of(context);
    final effectiveBackground = backgroundColor ?? colors.surface;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveBackground,
        border: showTopDivider
            ? Border(
                top: BorderSide(color: colors.borderSubtle, width: 1.0),
              )
            : null,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ArcaSpacing.xs,
            vertical: ArcaSpacing.xxs,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavigationTab(
                    item: items[i],
                    isSelected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _NavigationTab({
  required final ArcaNavigationItem item,
  required final bool isSelected,
  required final VoidCallback onTap,
}) extends StatefulWidget {
  @override
  State<_NavigationTab> createState() => _NavigationTabState();
}

class _NavigationTabState extends State<_NavigationTab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fgColor = widget.isSelected ? colors.primary : colors.textMuted;
    final pillColor = widget.isSelected
        ? colors.primarySubtle
        : _isHovered
        ? colors.surfaceSubtle
        : const Color(0x00000000);

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.item.semanticsLabel ?? widget.item.label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: FocusableActionDetector(
        onShowHoverHighlight: (hovered) => setState(() => _isHovered = hovered),
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: .opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ArcaSpacing.xxs),
              child: Column(
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                children: [
                  AnimatedContainer(
                    duration: ArcaUIControls.resolveDuration(
                      const Duration(milliseconds: 140),
                      context,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: ArcaSpacing.md,
                      vertical: ArcaSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: pillColor,
                      borderRadius: ArcaRadii.pill,
                    ),
                    child: Stack(
                      clipBehavior: .none,
                      children: [
                        IconTheme.merge(
                          data: IconThemeData(color: fgColor, size: 20.0),
                          child: widget.isSelected ? (widget.item.activeIcon ?? widget.item.icon) : widget.item.icon,
                        ),
                        if (widget.item.showBadge)
                          Positioned(
                            top: -2.0,
                            right: -4.0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.danger,
                                borderRadius: ArcaRadii.pill,
                              ),
                              child: const SizedBox(width: 7.0, height: 7.0),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    widget.item.label,
                    style: ArcaTypography.labelSmall.copyWith(
                      color: fgColor,
                      fontWeight: widget.isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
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
