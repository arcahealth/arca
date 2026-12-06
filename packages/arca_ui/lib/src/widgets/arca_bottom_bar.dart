import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

/// Bottom or inline action bar for Arca screens.
///
/// Anchors primary and secondary actions within thumb reach at the bottom of
/// a screen, or renders inline inside scrollable content when [inline] is true.
/// When both [leading] and [trailing] are provided, they are evenly spaced.
class const ArcaBottomBar({
  super.key,
  final Widget? leading,
  final Widget? trailing,
  final Widget? child,
  final EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: ArcaSpacing.md,
    vertical: ArcaSpacing.sm,
  ),
  final bool showTopDivider = false,
  final bool inline = false,
  final Color? backgroundColor,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (child != null) {
      content = child!;
    } else if (leading != null && trailing != null) {
      content = Row(
        children: [
          Expanded(child: leading!),
          const SizedBox(width: ArcaSpacing.sm),
          Expanded(child: trailing!),
        ],
      );
    } else if (trailing != null) {
      content = trailing!;
    } else if (leading != null) {
      content = Row(children: [Expanded(child: leading!)]);
    } else {
      return const SizedBox.shrink();
    }

    if (inline) {
      return Padding(
        padding: padding,
        child: content,
      );
    }

    final colors = ArcaTheme.of(context);
    final effectiveBackground = backgroundColor ?? colors.surface;

    return ChromaticBounce(
      material: material,
      mode: bounceMode,
      borderRadius: .zero,
      baseColor: effectiveBackground,
      borderWidth: 0.0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: showTopDivider
              ? Border(
                  top: BorderSide(color: colors.borderSubtle, width: 1.0),
                )
              : null,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: padding,
            child: content,
          ),
        ),
      ),
    );
  }
}
