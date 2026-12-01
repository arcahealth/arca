import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:arca/features/onboarding/presentation/bloc/onboarding_extraction_bloc.dart';
import 'package:arca/features/onboarding/presentation/screens/screens.dart';

final class _FakeDocumentService implements DocumentIntelligenceService {
  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async =>
      const ExtractedProfileData();

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async =>
      ExtractedProfileData(name: 'Picked ($filePath)', dob: '1990-01-01');

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async => ClinicalProfileTextParser.parse(rawText);
}

Widget _wrap(Widget child) => Directionality(textDirection: TextDirection.ltr, child: child);

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('WelcomeScreen Tests', () {
    testWidgets('renders display title and fires onStart and onSkip callbacks', (tester) async {
      _setViewport(tester);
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
      await tester.pumpAndSettle();

      expect(find.text('ARCA'), findsOneWidget);
      expect(find.textContaining('Your medical records'), findsOneWidget);

      final startBtn = find.text('Get Started');
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      expect(startCalled, isTrue);

      final skipBtn = find.text('Skip Setup');
      await tester.ensureVisible(skipBtn);
      await tester.tap(skipBtn);
      expect(skipCalled, isTrue);
    });
  });

  group('ExtractedReviewScreen Tests', () {
    testWidgets('renders extracted profile card and fires confirm/edit', (tester) async {
      _setViewport(tester);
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
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
      expect(find.text('Amoxicillin 500mg'), findsOneWidget);
      expect(find.text('100% On-Device'), findsOneWidget);

      final confirmBtn = find.text('Confirm & Create Vault');
      await tester.ensureVisible(confirmBtn);
      await tester.tap(confirmBtn);
      expect(confirmCalled, isTrue);

      final editBtn = find.text('Edit Details Manually');
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      expect(editCalled, isTrue);
    });

    testWidgets('renders empty defaults when extracted data omitted', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _wrap(ExtractedReviewScreen(onConfirm: () {}, onEditManually: () {})),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Date of Birth'), findsOneWidget);
      expect(find.text('Recognized Text'), findsNothing);
    });

    testWidgets('renders recognized OCR text card when rawText is provided', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _wrap(
          ExtractedReviewScreen(
            rawText: 'Patient Name\nAlex Morgan',
            onConfirm: () {},
            onEditManually: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recognized Text'), findsOneWidget);
      expect(find.text('OCR'), findsOneWidget);
      expect(find.text('Patient Name\nAlex Morgan'), findsOneWidget);
    });
  });

  group('UserNameScreen Tests', () {
    testWidgets('renders text field with microphone button and fires onContinue', (tester) async {
      _setViewport(tester);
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
      await tester.pumpAndSettle();

      expect(find.text('Personal Identity'), findsOneWidget);

      final micFinder = find.bySemanticsLabel('Dictate name with voice');
      expect(micFinder, findsOneWidget);

      await tester.ensureVisible(micFinder);
      await tester.tap(micFinder);
      expect(voiceInputCalled, isTrue);

      final textField = find.byType(EditableText);
      await tester.enterText(textField, 'Jane Doe');
      await tester.pumpAndSettle();

      final continueBtn = find.text('Continue to Overview');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      expect(enteredName, 'Jane Doe');
    });

    testWidgets('fallback voice simulation sets default name when onVoiceInput is null', (tester) async {
      _setViewport(tester);
      String? enteredName;

      await tester.pumpWidget(
        _wrap(UserNameScreen(onContinue: (name) => enteredName = name)),
      );
      await tester.pumpAndSettle();

      final micFinder = find.bySemanticsLabel('Dictate name with voice');
      await tester.ensureVisible(micFinder);
      await tester.tap(micFinder);
      await tester.pumpAndSettle();

      expect(find.text('Alex Morgan'), findsOneWidget);

      final continueBtn = find.text('Continue to Overview');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      expect(enteredName, 'Alex Morgan');
    });
  });

  group('DocumentScanScreen Tests', () {
    testWidgets('extracts clinical text and fires onExtracted', (tester) async {
      _setViewport(tester);
      ExtractedProfileData? extracted;
      var manualCalled = false;

      await tester.pumpWidget(
        _wrap(
          BlocProvider(
            create: (_) => OnboardingExtractionBloc(_FakeDocumentService()),
            child: DocumentScanScreen(
              onExtracted: (profile) => extracted = profile,
              onManualEntry: () => manualCalled = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(EditableText),
        'Name: Alex Morgan; DOB: 1988-04-12; Medication: Amoxicillin 500mg; Allergy: Penicillin',
      );
      await tester.tap(find.text('Extract On-Device'));
      await tester.pumpAndSettle();

      expect(extracted?.name, 'Alex Morgan');
      expect(extracted?.dob, '1988-04-12');
      expect(extracted?.medication, 'Amoxicillin 500mg');
      expect(extracted?.allergy, 'Penicillin');

      await tester.tap(find.text('Enter Manually'));
      expect(manualCalled, isTrue);
    });

    testWidgets('invokes image picker callback and triggers file extraction', (tester) async {
      _setViewport(tester);
      ExtractedProfileData? extracted;

      await tester.pumpWidget(
        _wrap(
          BlocProvider(
            create: (_) => OnboardingExtractionBloc(_FakeDocumentService()),
            child: DocumentScanScreen(
              onPickImage: () async => '/tmp/scan.png',
              onExtracted: (profile) => extracted = profile,
              onManualEntry: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scan Image'));
      await tester.pumpAndSettle();

      expect(extracted?.name, 'Picked (/tmp/scan.png)');
      expect(extracted?.dob, '1990-01-01');
    });

    testWidgets('invokes camera capture and PDF picker callbacks', (tester) async {
      _setViewport(tester);
      ExtractedProfileData? extracted;

      await tester.pumpWidget(
        _wrap(
          BlocProvider(
            create: (_) => OnboardingExtractionBloc(_FakeDocumentService()),
            child: DocumentScanScreen(
              onCapturePhoto: () async => '/tmp/camera.jpg',
              onPickPdf: () async => '/tmp/report.pdf',
              onExtracted: (profile) => extracted = profile,
              onManualEntry: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take Photo'));
      await tester.pumpAndSettle();
      expect(extracted?.name, 'Picked (/tmp/camera.jpg)');

      await tester.tap(find.text('Import PDF'));
      await tester.pumpAndSettle();
      expect(extracted?.name, 'Picked (/tmp/report.pdf)');
    });
  });
}
