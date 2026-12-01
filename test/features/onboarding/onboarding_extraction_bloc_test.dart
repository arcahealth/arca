import 'dart:typed_data';

import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:arca/features/onboarding/presentation/bloc/onboarding_extraction_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeDocumentIntelligenceService implements DocumentIntelligenceService {
  ExtractedProfileData nextProfile = const ExtractedProfileData(
    name: 'Alex Morgan',
    dob: '1988-04-12',
    medication: 'Amoxicillin 500mg',
    allergy: 'Penicillin',
  );
  Object? nextError;

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async {
    if (nextError != null) {
      throw nextError!;
    }
    return nextProfile;
  }

  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async {
    if (nextError != null) {
      throw nextError!;
    }
    return nextProfile;
  }

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async {
    if (nextError != null) {
      throw nextError!;
    }
    return nextProfile;
  }
}

void main() {
  group('OnboardingExtractionBloc', () {
    late _FakeDocumentIntelligenceService service;

    setUp(() {
      service = _FakeDocumentIntelligenceService();
    });

    blocTest<OnboardingExtractionBloc, OnboardingExtractionState>(
      'emits [Processing, Success] when file extraction succeeds',
      build: () => OnboardingExtractionBloc(service),
      act: (bloc) => bloc.add(
        const OnboardingDocumentFileRequested(filePath: '/tmp/lab.pdf', isPdf: true),
      ),
      expect: () => [
        const OnboardingExtractionProcessing(),
        OnboardingExtractionSuccess(service.nextProfile),
      ],
    );

    blocTest<OnboardingExtractionBloc, OnboardingExtractionState>(
      'emits [Processing, Success] when text extraction succeeds',
      build: () => OnboardingExtractionBloc(service),
      act: (bloc) => bloc.add(
        const OnboardingTextExtractionRequested('Name: Alex Morgan'),
      ),
      expect: () => [
        const OnboardingExtractionProcessing(),
        OnboardingExtractionSuccess(service.nextProfile),
      ],
    );

    blocTest<OnboardingExtractionBloc, OnboardingExtractionState>(
      'emits [Processing, Failure] when extraction throws',
      build: () {
        service.nextError = StateError('OCR failed');
        return OnboardingExtractionBloc(service);
      },
      act: (bloc) => bloc.add(
        OnboardingDocumentBytesRequested(bytes: Uint8List.fromList([1, 2, 3])),
      ),
      expect: () => [
        const OnboardingExtractionProcessing(),
        isA<OnboardingExtractionFailure>().having((s) => s.message, 'message', contains('OCR failed')),
      ],
    );
  });
}
