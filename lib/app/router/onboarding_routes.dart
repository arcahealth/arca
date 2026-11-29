import 'package:arca/app/router/router.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/onboarding/presentation/screens/screens.dart';

/// Sealed application route hierarchy for the onboarding module.
sealed class const OnboardingRoute() extends KaiselRoute {
  const factory welcome() = _OnboardingWelcome;
  const factory extractedReview({
    String extractedName,
    String extractedDob,
    String extractedMedication,
    String extractedAllergy,
  }) = _OnboardingExtractedReview;
  const factory userName({String? initialName}) = _OnboardingUserName;
}

final class const _OnboardingWelcome() extends OnboardingRoute;
final class const _OnboardingExtractedReview({
  final String extractedName = '',
  final String extractedDob = '',
  final String extractedMedication = '',
  final String extractedAllergy = '',
}) extends OnboardingRoute;

final class const _OnboardingUserName({final String? initialName}) extends OnboardingRoute;

/// Self-contained routing module managing the onboarding flow.
final class const OnboardingModule() extends RouteModule<OnboardingRoute> {
  @override
  List<OnboardingRoute> get initialStack => const [.welcome()];

  @override
  Widget buildPage(BuildContext context, OnboardingRoute route) {
    final kvStore = CircuitProvider.of(context).get<KeyValueStore>();

    return switch (route) {
      _OnboardingWelcome() => WelcomeScreen(
        onStart: () => context.push(const OnboardingRoute.userName()),
        onSkip: () async {
          await kvStore.setBool(.hasOnboarded, true);

          if (context.mounted) {
            context.router<ArcaRoute>().set([.dashboard()]);
          }
        },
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
      ) =>
        ExtractedReviewScreen(
          extractedName: extractedName,
          extractedDob: extractedDob,
          extractedMedication: extractedMedication,
          extractedAllergy: extractedAllergy,
          onConfirm: () async {
            await kvStore.setBool(.hasOnboarded, true);

            if (context.mounted) {
              context.router<ArcaRoute>().set([.dashboard()]);
            }
          },
          onEditManually: () => context.push(
            OnboardingRoute.userName(initialName: extractedName),
          ),
          onBack: () => context.pop(),
        ),
    };
  }
}

/// Codec serializing and deserializing the onboarding flow routes and deep link stacks.
final class const OnboardingModuleCodec() extends ModuleStackCodec<OnboardingRoute> {
  @override
  List<String> encode(List<OnboardingRoute> stack) => switch (stack.last) {
    _OnboardingWelcome() => const [],
    _OnboardingUserName() => const ['manual'],
    _OnboardingExtractedReview() => const ['overview'],
  };

  @override
  List<OnboardingRoute>? decode(List<String> segments) => switch (segments) {
    [] || [''] || ['/'] => const [.welcome()],
    ['manual'] => const [.welcome(), .userName()],
    ['overview'] => const [.welcome(), .userName(), .extractedReview()],
    _ => null,
  };
}
