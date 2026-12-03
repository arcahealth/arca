import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arca_ui/arca_ui.dart';

void main() {
  group('Accessibility Baseline Tests', () {
    testWidgets('ArcaButton enforces minimum 48x48 tap target and semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ArcaButton(
              label: 'Test Tap',
              semanticsLabel: 'Test tap action',
              onPressed: () {},
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(ArcaButton);
      expect(buttonFinder, findsOneWidget);

      final size = tester.getSize(buttonFinder);
      expect(
        size.height,
        greaterThanOrEqualTo(48.0),
        reason: 'Touch target height must meet minimum 48 dp accessibility guideline',
      );
      expect(
        size.width,
        greaterThanOrEqualTo(48.0),
        reason: 'Touch target width must meet minimum 48 dp accessibility guideline',
      );

      // Verify semantics
      expect(
        tester.getSemantics(buttonFinder),
        matchesSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          label: 'Test tap action',
          hasTapAction: true,
        ),
      );
    });

    testWidgets(
      'ArcaNavigationBar enforces minimum 48x48 tap targets and selection semantics',
      (tester) async {
        var selected = 0;
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: Align(
              alignment: .bottomCenter,
              child: ArcaNavigationBar(
                selectedIndex: 0,
                onSelected: (index) => selected = index,
                items: const [
                  ArcaNavigationItem(
                    label: 'Vault',
                    icon: SizedBox.square(dimension: 20.0),
                  ),
                  ArcaNavigationItem(
                    label: 'Records',
                    icon: SizedBox.square(dimension: 20.0),
                    semanticsLabel: 'Clinical records',
                  ),
                ],
              ),
            ),
          ),
        );

        final vaultText = find.text('Vault');
        final recordsText = find.text('Records');
        expect(vaultText, findsOneWidget);
        expect(recordsText, findsOneWidget);

        final vaultSemantics = tester.getSemantics(
          find.bySemanticsLabel('Vault'),
        );
        expect(
          vaultSemantics,
          matchesSemantics(
            isButton: true,
            isSelected: true,
            hasSelectedState: true,
            label: 'Vault',
            hasTapAction: true,
          ),
        );

        final recordsTarget = find.bySemanticsLabel('Clinical records');
        final recordsSize = tester.getSize(recordsTarget);
        expect(recordsSize.width, greaterThanOrEqualTo(48.0));
        expect(recordsSize.height, greaterThanOrEqualTo(48.0));

        await tester.tap(recordsTarget);
        expect(selected, 1);
      },
    );

    testWidgets(
      'ArcaIconButton, ArcaSegmentedControl, and ArcaStepper meet 48dp and semantics',
      (tester) async {
        var iconTapped = false;
        var segment = 'a';
        var stepperValue = 10;

        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: .min,
                children: [
                  ArcaIconButton(
                    icon: const SizedBox.square(dimension: 20.0),
                    semanticsLabel: 'Add record',
                    onPressed: () => iconTapped = true,
                  ),
                  SizedBox(
                    width: 240.0,
                    child: ArcaSegmentedControl<String>(
                      selectedValue: segment,
                      onChanged: (v) => setState(() => segment = v),
                      segments: const [
                        ArcaSegment(value: 'a', label: 'A'),
                        ArcaSegment(value: 'b', label: 'B'),
                      ],
                    ),
                  ),
                  ArcaStepper(
                    value: stepperValue,
                    onChanged: (v) => setState(() => stepperValue = v),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(ArcaIconButton)).width,
          greaterThanOrEqualTo(48.0),
        );
        expect(
          tester.getSize(find.byType(ArcaIconButton)).height,
          greaterThanOrEqualTo(48.0),
        );
        await tester.tap(find.byType(ArcaIconButton));
        expect(iconTapped, isTrue);

        await tester.tap(find.text('B'));
        await tester.pumpAndSettle();
        expect(segment, 'b');

        await tester.drag(
          find.byType(ArcaSegmentedControl<String>),
          const Offset(-120.0, 0.0),
        );
        await tester.pumpAndSettle();
        expect(segment, 'a');

        await tester.tap(find.bySemanticsLabel('Increase value'));
        expect(stepperValue, 11);
      },
    );

    testWidgets(
      'ArcaProgressBar animates intermediate percentage values smoothly',
      (tester) async {
        var progress = 0.25;
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: .min,
                children: [
                  ArcaProgressBar(
                    value: progress,
                    showPercentage: true,
                  ),
                  ArcaButton(
                    label: 'Next',
                    onPressed: () => setState(() => progress = 0.75),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('25%'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('25%'), findsNothing);
        expect(find.text('75%'), findsNothing);

        await tester.pumpAndSettle();
        expect(find.text('75%'), findsOneWidget);
      },
    );
  });
}
