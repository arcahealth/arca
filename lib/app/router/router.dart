import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

/// Flat sealed route hierarchy for Arca.
sealed class const ArcaRoute() extends KaiselRoute {
  const factory welcome() = _WelcomeRoute;
  const factory home() = _HomeRoute;
  const factory settings() = _SettingsRoute;
}

final class const _WelcomeRoute() extends ArcaRoute;
final class const _HomeRoute() extends ArcaRoute;
final class const _SettingsRoute() extends ArcaRoute;

/// Configures the root application router and startup route resolution.
abstract final class ArcaRouter {
  /// Resolves the initial route from persisted onboarding state.
  static Future<ArcaRoute> resolveInitialRouteFrom(KeyValueStore store) async {
    final hasOnboarded = await store.get(AppStorageKeys.initialOnboardingCompleted);
    return switch (hasOnboarded) {
      true => const .home(),
      _ => const .welcome(),
    };
  }

  /// Creates the flat Kaisel router configuration for `welcome`, `home`, and `settings`.
  static KaiselRouterConfig<ArcaRoute> create({required ArcaRoute initialRoute}) {
    Future<void> completeOnboarding(BuildContext context, KeyValueStore store) async {
      await store.set(AppStorageKeys.initialOnboardingCompleted, true);
      if (context.mounted) {
        context.router<ArcaRoute>().set([const .home()]);
      }
    }

    return KaiselRouterConfig<ArcaRoute>(
      initial: initialRoute,
      builder: (context, route) {
        final kvStore = CircuitProvider.of(context).get<KeyValueStore>();
        return switch (route) {
          _WelcomeRoute() => WelcomeScreen(
            onStart: () => completeOnboarding(context, kvStore),
            onSkip: () => completeOnboarding(context, kvStore),
          ),
          _HomeRoute() => SafeArea(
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
                const Expanded(child: Center(child: Text('Home'))),
              ],
            ),
          ),
          _SettingsRoute() => SettingsScreen(
            store: kvStore,
            onBack: () => context.router<ArcaRoute>().pop(),
            onResetSuccess: () => context.router<ArcaRoute>().set([const .welcome()]),
          ),
        };
      },
    );
  }
}
