import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

/// Compact, system-adaptive header bar for Arca screens.
class const ArcaHeader({
  required final String title,
  super.key,
  final String? subtitle,
  final Widget? leading,
  final Widget? trailing,
  final bool showBottomDivider = false,
  final Color? backgroundColor,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final effectiveBackground = backgroundColor ?? colors.background;

    return ChromaticBounce(
      material: material,
      mode: bounceMode,
      borderRadius: .zero,
      baseColor: effectiveBackground,
      borderWidth: 0.0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: showBottomDivider
              ? Border(
                  bottom: BorderSide(color: colors.borderSubtle, width: 1.0),
                )
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ArcaSpacing.md,
            vertical: ArcaSpacing.xs,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.maybeTextScalerOf(context)?.scale(10) ?? 10.0;
              final isStacked = constraints.maxWidth < 420 || textScale > 13.0;
              final titleStyle = ArcaTypography.title.copyWith(
                color: colors.textPrimary,
              );
              final subtitleStyle = ArcaTypography.caption.copyWith(
                color: colors.textMuted,
              );

              if (isStacked && trailing != null) {
                return Column(
                  crossAxisAlignment: .stretch,
                  mainAxisSize: .min,
                  children: [
                    Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: ArcaSpacing.sm),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            mainAxisSize: .min,
                            children: [
                              Text(
                                title,
                                style: titleStyle,
                                maxLines: 2,
                                overflow: .ellipsis,
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: ArcaSpacing.xxs),
                                Text(
                                  subtitle!,
                                  style: subtitleStyle,
                                  maxLines: 2,
                                  overflow: .ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ArcaSpacing.xs),
                    Align(alignment: .centerRight, child: trailing!),
                  ],
                );
              }

              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48.0),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: ArcaSpacing.sm),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        mainAxisSize: .min,
                        children: [
                          Text(
                            title,
                            style: titleStyle,
                            maxLines: 2,
                            overflow: .ellipsis,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: ArcaSpacing.xxs),
                            Text(
                              subtitle!,
                              style: subtitleStyle,
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: ArcaSpacing.sm),
                      trailing!,
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
