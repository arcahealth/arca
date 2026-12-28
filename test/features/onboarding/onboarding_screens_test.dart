import 'package:arca/features/onboarding/presentation/screens/screens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => Directionality(textDirection: .ltr, child: child);

void main() {
  group('WelcomeScreen Tests', () {
    testWidgets('renders title and fires onStart and onSkip callbacks', (tester) async {
      var startCalled = false;
      var skipCalled = false;

      await tester.pumpWidget(
        _wrap(
          WelcomeScreen(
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
  });

  group('ExtractedReviewScreen Tests', () {
    testWidgets('renders profile data and fires confirm/edit', (tester) async {
      var confirmCalled = false;
      var editCalled = false;

      await tester.pumpWidget(
        _wrap(
          ExtractedReviewScreen(
            extractedName: 'Alex Morgan',
            extractedDob: '1988-04-12',
            extractedMedication: 'Amoxicillin 500mg',
            extractedAllergy: 'Penicillin',
            onConfirm: () => confirmCalled = true,
            onEditManually: () => editCalled = true,
          ),
        ),
      );

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
      expect(find.text('Amoxicillin 500mg'), findsOneWidget);
      expect(find.text('100% On-Device'), findsOneWidget);

      await tester.tap(find.text('Confirm & Create Vault'));
      expect(confirmCalled, isTrue);

      await tester.tap(find.text('Edit Details Manually'));
      expect(editCalled, isTrue);
    });

    testWidgets('renders empty defaults when extracted data omitted', (tester) async {
      await tester.pumpWidget(
        _wrap(ExtractedReviewScreen(onConfirm: () {}, onEditManually: () {})),
      );

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Date of Birth'), findsOneWidget);
      expect(find.text('Recognized Text'), findsNothing);
    });

    testWidgets('renders recognized text when rawText is provided', (tester) async {
      await tester.pumpWidget(
        _wrap(
          ExtractedReviewScreen(
            rawText: 'Patient Name\nAlex Morgan',
            onConfirm: () {},
            onEditManually: () {},
          ),
        ),
      );

      expect(find.text('Recognized Text'), findsOneWidget);
      expect(find.text('OCR'), findsOneWidget);
      expect(find.text('Patient Name\nAlex Morgan'), findsOneWidget);
    });
  });

  group('UserNameScreen Tests', () {
    testWidgets('renders EditableText with voice callback and fires onContinue', (tester) async {
      String? enteredName;
      var voiceInputCalled = false;

      await tester.pumpWidget(
        _wrap(
          UserNameScreen(
            onContinue: (name) => enteredName = name,
            onVoiceInput: () => voiceInputCalled = true,
          ),
        ),
      );

      expect(find.text('Personal Identity'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Dictate name with voice'));
      expect(voiceInputCalled, isTrue);

      await tester.enterText(find.byType(EditableText), 'Jane Doe');
      await tester.pump();

      await tester.tap(find.text('Continue to Overview'));
      expect(enteredName, 'Jane Doe');
    });

    testWidgets('fallback voice simulation sets default name when onVoiceInput is null', (tester) async {
      String? enteredName;

      await tester.pumpWidget(
        _wrap(UserNameScreen(onContinue: (name) => enteredName = name)),
      );

      await tester.tap(find.bySemanticsLabel('Dictate name with voice'));
      await tester.pump();

      expect(find.text('Alex Morgan'), findsOneWidget);
      await tester.tap(find.text('Continue to Overview'));
      expect(enteredName, 'Alex Morgan');
    });
  });
}
