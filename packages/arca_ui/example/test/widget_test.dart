import 'package:arca_ui_gallery/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ArcaUIGalleryApp switches between all component tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const ArcaUIGalleryApp());
    expect(find.text('Arca UI Gallery'), findsOneWidget);
    expect(find.text('TYPOGRAPHY'), findsOneWidget);

    await tester.tap(find.text('Actions'));
    await tester.pump();
    expect(find.text('BUTTON VARIANTS'), findsOneWidget);

    await tester.tap(find.text('Controls'));
    await tester.pump();
    expect(find.text('SWITCHES'), findsOneWidget);

    await tester.tap(find.text('Status'));
    await tester.pump();
    expect(find.text('BADGES'), findsOneWidget);

    await tester.tap(find.text('Layout'));
    await tester.pump();
    expect(find.text('CARD'), findsOneWidget);
    expect(find.text('DIVIDER'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Open Bottom Sheet'), 100);
    await tester.tap(find.text('Open Bottom Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Lab Record Details'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Lab Record Details'), findsNothing);

    await tester.tap(find.text('Open Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Entry'), findsNWidgets(2));
  });
}
