import 'package:arca_ui/arca_ui.dart';
import 'package:arca_ui/src/previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArcaButton sizing', () {
    testWidgets('shrinks to content under loose constraints', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: Center(
            child: ArcaButton(label: 'Add', onPressed: () {}),
          ),
        ),
      );

      final size = tester.getSize(find.byType(ArcaButton));
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.width, lessThan(200.0));
      expect(size.height, greaterThanOrEqualTo(48.0));
      expect(size.height, lessThan(100.0));
    });
  });

  group('Widget previews render without layout errors', () {
    testWidgets('unconstrained previews render in unbounded viewport', (
      tester,
    ) async {
      final previews = [
        previewArcaTypography(),
        previewArcaRadii(),
        previewArcaBadges(),
        previewArcaButtons(),
        previewArcaSegmentedAndStepper(),
        previewArcaCard(),
        previewArcaDivider(),
        previewArcaProgressBar(),
        previewArcaTextField(),
        previewArcaSwitch(),
        previewArcaBottomSheet(),
        previewArcaMenu(),
      ];

      for (final preview in previews) {
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: SingleChildScrollView(
              scrollDirection: .horizontal,
              child: SingleChildScrollView(
                child: arcaPreviewWrapper(preview),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: SingleChildScrollView(
            scrollDirection: .horizontal,
            child: SingleChildScrollView(
              child: previewArcaColorSchemes(),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sized previews render within their PreviewSizes bounds', (
      tester,
    ) async {
      await tester.pumpWidget(
        Center(
          child: SizedBox.fromSize(
            size: PreviewSizes.bar,
            child: arcaPreviewWrapper(previewArcaHeader()),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        Center(
          child: SizedBox.fromSize(
            size: PreviewSizes.bar,
            child: arcaPreviewWrapper(previewArcaBottomBar()),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        Center(
          child: SizedBox.fromSize(
            size: PreviewSizes.scaffold,
            child: previewArcaScaffold(),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        Center(
          child: SizedBox.fromSize(
            size: PreviewSizes.bar,
            child: arcaPreviewWrapper(previewArcaNavigationBar()),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        Center(
          child: SizedBox.fromSize(
            size: PreviewSizes.scaffold,
            child: previewArcaScrollableScaffold(),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
