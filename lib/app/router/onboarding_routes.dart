import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaisel/kaisel.dart';

import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/onboarding/presentation/bloc/onboarding_extraction_bloc.dart';
import 'package:arca/features/onboarding/presentation/screens/screens.dart';

/// Sealed application route hierarchy for the onboarding module.
sealed class const OnboardingRoute() extends KaiselRoute {
  const factory welcome() = _OnboardingWelcome;
  const factory documentScan() = _OnboardingDocumentScan;
  const factory extractedReview({
    String extractedName,
    String extractedDob,
    String extractedMedication,
    String extractedAllergy,
    String rawText,
  }) = _OnboardingExtractedReview;
  const factory userName({String? initialName}) = _OnboardingUserName;
}

final class const _OnboardingWelcome() extends OnboardingRoute;
final class const _OnboardingDocumentScan() extends OnboardingRoute;
final class const _OnboardingExtractedReview({
  final String extractedName = '',
  final String extractedDob = '',
  final String extractedMedication = '',
  final String extractedAllergy = '',
  final String rawText = '',
}) extends OnboardingRoute;

final class const _OnboardingUserName({final String? initialName}) extends OnboardingRoute;

/// Self-contained routing module managing the onboarding flow.
final class const OnboardingModule() extends RouteModule<OnboardingRoute> {
  Future<void> _markOnboarded(BuildContext context, KeyValueStore store) async {
    await store.set(AppStorageKeys.initialOnboardingCompleted, true);

    if (context.mounted) {
      context.router<ArcaRoute>().set([.dashboard()]);
    }
  }

  @override
  List<OnboardingRoute> get initialStack => const [.welcome()];

  @override
  Widget buildPage(BuildContext context, OnboardingRoute route) {
    final circuit = CircuitProvider.of(context);
    final kvStore = circuit.get<KeyValueStore>();

    return switch (route) {
      _OnboardingWelcome() => WelcomeScreen(
        onStart: () => context.push(const OnboardingRoute.userName()),
        onScanDocument: () => context.push(const OnboardingRoute.documentScan()),
        onSkip: () => _markOnboarded(context, kvStore),
      ),
      _OnboardingDocumentScan() => BlocProvider(
        create: (_) => OnboardingExtractionBloc(
          circuit.get<DocumentIntelligenceService>(),
        ),
        child: Builder(
          builder: (context) {
            final picker = circuit.get<DocumentPickerService>();
            return DocumentScanScreen(
              onCapturePhoto: picker.captureImageFromCamera,
              onPickImage: picker.pickImageFromGallery,
              onPickPdf: picker.pickPdfFile,
              onExtracted: (profile) => context.push(
                OnboardingRoute.extractedReview(
                  extractedName: profile.name,
                  extractedDob: profile.dob,
                  extractedMedication: profile.medication,
                  extractedAllergy: profile.allergy,
                  rawText: profile.rawText,
                ),
              ),
              onManualEntry: () => context.push(const OnboardingRoute.userName()),
              onBack: () => context.pop(),
            );
          },
        ),
      ),
      _OnboardingUserName(:final initialName) => UserNameScreen(
        initialName: initialName,
        onContinue: (name) => context.push(
          OnboardingRoute.extractedReview(extractedName: name),
        ),
        onBack: () => context.pop(),
      ),
      _OnboardingExtractedReview(
        :final extractedName,
        :final extractedDob,
        :final extractedMedication,
        :final extractedAllergy,
        :final rawText,
      ) =>
        ExtractedReviewScreen(
          extractedName: extractedName,
          extractedDob: extractedDob,
          extractedMedication: extractedMedication,
          extractedAllergy: extractedAllergy,
          rawText: rawText,
          onConfirm: () => _markOnboarded(context, kvStore),
          onEditManually: () => context.push(
            OnboardingRoute.userName(initialName: extractedName),
          ),
          onBack: () => context.pop(),
        ),
    };
  }
}
