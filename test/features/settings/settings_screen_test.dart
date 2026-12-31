import 'package:arca/features/settings/settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap({VoidCallback? onBack}) => Directionality(
    textDirection: .ltr,
    child: SettingsScreen(onBack: onBack),
  );

  group('SettingsScreen', () {
    testWidgets('Back button fires onBack callback', (tester) async {
      var backPressed = false;
      await tester.pumpWidget(wrap(onBack: () => backPressed = true));

      await tester.tap(find.text('Back'));
      expect(backPressed, isTrue);
    });

    testWidgets('enforces minimum 48x48 dp touch target and semantic label', (tester) async {
      await tester.pumpWidget(wrap(onBack: () {}));

      final size = tester.getSize(find.bySemanticsLabel('Go back'));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
