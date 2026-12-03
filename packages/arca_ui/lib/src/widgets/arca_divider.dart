import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Clean 1px hairline divider for clinical sections and grouped cards.
///
/// Adapts to [ArcaTheme.of(context)] when [color] is omitted.
class const ArcaDivider({
  super.key,
  final Color? color,
  final double thickness = 1.0,
  final EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
    vertical: ArcaSpacing.md,
  ),
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? ArcaTheme.of(context).borderSubtle;
    return Padding(
      padding: margin,
      child: SizedBox(
        height: thickness,
        width: double.infinity,
        child: ColoredBox(color: effectiveColor),
      ),
    );
  }
}
