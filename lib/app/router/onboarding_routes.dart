import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/onboarding/presentation/screens/screens.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

/// Sealed application route hierarchy for the onboarding module.
sealed class const OnboardingRoute() extends KaiselRoute {
  const factory welcome() = _OnboardingWelcome;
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
    final kvStore = CircuitProvider.of(context).get<KeyValueStore>();

    return switch (route) {
      _OnboardingWelcome() => WelcomeScreen(
        onStart: () => context.push(const OnboardingRoute.userName()),
        onSkip: () => _markOnboarded(context, kvStore),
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
