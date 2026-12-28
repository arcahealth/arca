import 'package:arca/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('WelcomeScreen renders title and fires onStart and onSkip callbacks', (tester) async {
    var startCalled = false;
    var skipCalled = false;

    await tester.pumpWidget(
      Directionality(
        textDirection: .ltr,
        child: WelcomeScreen(
          onStart: () => startCalled = true,
          onSkip: () => skipCalled = true,
        ),
      ),
    );

    expect(find.text('ARCA'), findsOneWidget);
    expect(find.textContaining('Your medical records'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    expect(startCalled, isTrue);

    await tester.tap(find.text('Skip Setup'));
    expect(skipCalled, isTrue);
  });
}
