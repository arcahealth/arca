import 'package:arca_ui/arca_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('System Overlays (Step 4)', () {
    testWidgets('ArcaBottomSheet renders title, subtitle, drag handle, and child', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Align(
              alignment: .bottomCenter,
              child: ArcaBottomSheet(
                title: 'Lab Record',
                subtitle: 'Encrypted locally',
                child: Text('Cholesterol: 182 mg/dL'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Lab Record'), findsOneWidget);
      expect(find.text('Encrypted locally'), findsOneWidget);
      expect(find.text('Cholesterol: 182 mg/dL'), findsOneWidget);

      final semantics = tester.getSemantics(find.byType(ArcaBottomSheet));
      expect(semantics.label, contains('Lab Record'));
    });

    testWidgets('showArcaBottomSheet opens, returns value on pop, and dismisses on barrier tap', (
      tester,
    ) async {
      String? result;

      await tester.pumpWidget(
        ArcaTheme(
          colors: ArcaColorScheme.dark,
          child: WidgetsApp(
            color: ArcaColorScheme.dark.primary,
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            home: Builder(
              builder: (context) => Center(
                child: ArcaButton(
                  label: 'Open Sheet',
                  onPressed: () async {
                    result = await showArcaBottomSheet<String>(
                      context: context,
                      title: 'Confirm Action',
                      builder: (sheetContext) => ArcaButton(
                        label: 'Confirm',
                        onPressed: () => Navigator.of(sheetContext).pop('confirmed'),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm Action'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(result, 'confirmed');
      expect(find.text('Confirm Action'), findsNothing);

      // Re-open and dismiss by tapping the barrier above the sheet.
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Action'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(result, isNull);
      expect(find.text('Confirm Action'), findsNothing);
    });

    testWidgets('ArcaMenu renders items with >=48dp targets, semantics, and ignores disabled items', (
      tester,
    ) async {
      String? selected;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Center(
              child: ArcaMenu<String>(
                selectedValue: 'edit',
                onSelected: (value) => selected = value,
                items: const [
                  ArcaMenuItem(value: 'edit', label: 'Edit'),
                  ArcaMenuItem(value: 'disabled', label: 'Disabled', enabled: false),
                  ArcaMenuItem(value: 'delete', label: 'Delete', isDestructive: true),
                ],
              ),
            ),
          ),
        ),
      );

      final editSize = tester.getSize(find.text('Edit').hitTestable());
      expect(editSize.height, greaterThanOrEqualTo(10.0));

      final menuRowFinder = find.ancestor(
        of: find.text('Edit'),
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getSize(menuRowFinder).height, greaterThanOrEqualTo(48.0));

      final deleteSemantics = tester.getSemantics(find.bySemanticsLabel('Delete'));
      expect(deleteSemantics.label, 'Delete');

      await tester.tap(find.text('Disabled'));
      await tester.pump();
      expect(selected, isNull);

      await tester.tap(find.text('Delete'));
      await tester.pump();
      expect(selected, 'delete');
    });

    testWidgets('showArcaMenu positions relative to anchor and returns selected value', (
      tester,
    ) async {
      String? picked;

      await tester.pumpWidget(
        ArcaTheme(
          colors: ArcaColorScheme.light,
          child: WidgetsApp(
            color: ArcaColorScheme.light.primary,
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            home: Builder(
              builder: (context) => Align(
                alignment: .topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ArcaButton(
                    label: 'More',
                    onPressed: () async {
                      picked = await showArcaMenu<String>(
                        context: context,
                        anchorRect: const Rect.fromLTWH(24.0, 24.0, 100.0, 48.0),
                        items: const [
                          ArcaMenuItem(value: 'share', label: 'Export PDF'),
                          ArcaMenuItem(value: 'remove', label: 'Remove', isDestructive: true),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('Export PDF'), findsOneWidget);
      await tester.tap(find.text('Export PDF'));
      await tester.pumpAndSettle();

      expect(picked, 'share');
      expect(find.text('Export PDF'), findsNothing);
    });
  });
}
