import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Collapsing editorial sliver header for scrollable Arca screens.
///
/// Expands to an editorial `Lora` headline with optional [subtitle] and
/// collapses smoothly into a compact pinned bar with [leading] and [trailing]
/// actions as the user scrolls.
class const ArcaSliverHeader({
  required final String title,
  super.key,
  final String? subtitle,
  final Widget? leading,
  final Widget? trailing,
  final bool pinned = true,
  final bool floating = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final minExtent = (24.0 * textScale + ArcaSpacing.sm * 2).clamp(56.0, 112.0);
    final expandedDelta = (subtitle != null ? 68.0 : 44.0) * textScale.clamp(1.0, 1.5);
    final maxExtent = minExtent + expandedDelta;

    return SliverPersistentHeader(
      pinned: pinned,
      floating: floating,
      delegate: _ArcaSliverHeaderDelegate(
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: trailing,
        colors: colors,
        minHeight: minExtent,
        maxHeight: maxExtent,
      ),
    );
  }
}

class _ArcaSliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _ArcaSliverHeaderDelegate({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.trailing,
    required this.colors,
    required this.minHeight,
    required this.maxHeight,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final ArcaColorScheme colors;
  final double minHeight;
  final double maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final t = (shrinkOffset / range).clamp(0.0, 1.0);

    final bgColor = Color.lerp(colors.background, colors.surface, t)!;
    final borderColor = Color.lerp(
      const Color(0x00000000),
      colors.borderSubtle,
      ((t - 0.65) / 0.35).clamp(0.0, 1.0),
    )!;

    final expandedOpacity = (1.0 - t * 2.2).clamp(0.0, 1.0);
    final compactOpacity = ((t - 0.35) / 0.65).clamp(0.0, 1.0);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1.0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ArcaSpacing.md),
        child: Stack(
          fit: .expand,
          children: [
            // Compact pinned row (leading + title + trailing)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: minExtent,
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: ArcaSpacing.sm),
                  ],
                  Expanded(
                    child: Opacity(
                      opacity: compactOpacity,
                      child: Text(
                        title,
                        style: ArcaTypography.title.copyWith(
                          color: colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: ArcaSpacing.sm),
                    trailing!,
                  ],
                ],
              ),
            ),

            // Expanded editorial title + subtitle at bottom
            if (expandedOpacity > 0.0)
              Positioned(
                left: 0,
                right: 0,
                bottom: lerpDouble(ArcaSpacing.sm, ArcaSpacing.xs, t)!,
                child: IgnorePointer(
                  ignoring: expandedOpacity < 0.1,
                  child: Opacity(
                    opacity: expandedOpacity,
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisSize: .min,
                      children: [
                        Text(
                          title,
                          style: ArcaTypography.headline.copyWith(
                            color: colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: ArcaSpacing.xxs),
                          Text(
                            subtitle!,
                            style: ArcaTypography.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ArcaSliverHeaderDelegate oldDelegate) =>
      title != oldDelegate.title ||
      subtitle != oldDelegate.subtitle ||
      leading != oldDelegate.leading ||
      trailing != oldDelegate.trailing ||
      colors != oldDelegate.colors ||
      minHeight != oldDelegate.minHeight ||
      maxHeight != oldDelegate.maxHeight;
}
