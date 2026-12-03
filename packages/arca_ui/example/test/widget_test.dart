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
    expect(find.text('CARD & DIVIDER'), findsOneWidget);
  });
}
