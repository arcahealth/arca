import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

/// Top-level layout container for Arca screens.
///
/// Supports both sliver-based scrollable layouts ([slivers], including
/// [ArcaSliverHeader]) and standard [body] layouts, with optional pinned
/// [header], [bottomBar], and top-level [navigationBar].
class const ArcaScaffold({
  super.key,
  final Widget? body,
  final List<Widget>? slivers,
  final Widget? header,
  final Widget? bottomBar,
  final Widget? navigationBar,
  final Color? backgroundColor,
  final ScrollController? scrollController,
}) extends StatelessWidget {
  this
    : assert(
        body != null || slivers != null,
        'ArcaScaffold requires either body or slivers.',
      );

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final effectiveBackground = backgroundColor ?? colors.background;
    final hasBottomChrome = bottomBar != null || navigationBar != null;

    final Widget mainContent;
    if (slivers != null) {
      mainContent = CustomScrollView(
        controller: scrollController,
        slivers: [
          ...slivers!,
          if (!hasBottomChrome)
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.paddingOf(context).bottom + ArcaSpacing.md,
              ),
            ),
        ],
      );
    } else {
      mainContent = body!;
    }

    return ColoredBox(
      color: effectiveBackground,
      child: ChromaticLightScope(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Expanded(
              child: SafeArea(
                bottom: !hasBottomChrome,
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    ?header,
                    Expanded(child: mainContent),
                  ],
                ),
              ),
            ),
            ?bottomBar,
            ?navigationBar,
          ],
        ),
      ),
    );
  }
}
