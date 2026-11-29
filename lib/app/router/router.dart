import 'package:arca/app/router/onboarding_routes.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

/// Sealed application route hierarchy for Arca.
sealed class const ArcaRoute() extends KaiselRoute {
  const factory onboarding() = OnboardingMount;
  const factory dashboard() = DashboardMount;
}

final class const OnboardingMount() extends ArcaRoute;
final class const DashboardMount() extends ArcaRoute;

/// Static namespace configuring the root application router.
abstract final class ArcaRouter {
  /// Resolves the starting [ArcaRoute] from persisted onboarding state.
  static Future<ArcaRoute> resolveInitialRouteFrom(KeyValueStore store) async {
    final hasOnboarded = await store.get(
      AppStorageKeys.initialOnboardingCompleted,
    );
    return switch (hasOnboarded) {
      true => const DashboardMount(),
      _ => const OnboardingMount(),
    };
  }

  /// Constructs the top-level Kaisel router configuration with sealed-route pattern matching.
  static KaiselRouterConfig<ArcaRoute> create({
    required ArcaRoute initialRoute,
  }) {
    final onboardingModule = OnboardingModule();

    return KaiselRouterConfig<ArcaRoute>(
      initial: initialRoute,
      builder: (context, route) => switch (route) {
        OnboardingMount() => KaiselModuleMount(module: onboardingModule),
        DashboardMount() => const ArcaScaffold(
          body: Center(
            child: Text('Dashboard'),
          ),
        ),
      },
    );
  }
}
