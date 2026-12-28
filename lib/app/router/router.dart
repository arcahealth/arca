import 'package:arca/app/router/onboarding_routes.dart';
import 'package:arca/app/router/settings_routes.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

/// Sealed application route hierarchy for Arca.
sealed class const ArcaRoute() extends KaiselRoute {
  const factory onboarding() = OnboardingMount;
  const factory dashboard() = DashboardMount;
  const factory settings() = SettingsMount;
}

final class const OnboardingMount() extends ArcaRoute;
final class const DashboardMount() extends ArcaRoute;
final class const SettingsMount() extends ArcaRoute;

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
    const onboardingModule = OnboardingModule();
    const settingsModule = SettingsModule();

    return KaiselRouterConfig<ArcaRoute>(
      initial: initialRoute,
      builder: (context, route) => switch (route) {
        OnboardingMount() => const KaiselModuleMount(module: onboardingModule),
        DashboardMount() => SafeArea(
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  const Text('Arca'),
                  Semantics(
                    button: true,
                    label: 'Open settings',
                    excludeSemantics: true,
                    onTap: () => context.router<ArcaRoute>().push(const .settings()),
                    child: GestureDetector(
                      onTap: () => context.router<ArcaRoute>().push(const .settings()),
                      behavior: .opaque,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        child: const Center(child: Text('Settings')),
                      ),
                    ),
                  ),
                ],
              ),
              const Expanded(child: Center(child: Text('Dashboard'))),
            ],
          ),
        ),
        SettingsMount() => const KaiselModuleMount(module: settingsModule),
      },
    );
  }
}
