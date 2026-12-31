import 'package:arca/app/storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Flat typed routes for Arca.
enum ArcaRoute(final String path) {
  welcome('/welcome'),
  home('/'),
  settings('/settings'),
}

/// Resolves the initial route from persisted onboarding state.
Future<ArcaRoute> resolveInitialRouteFrom(KeyValueStorage store) async {
  final hasOnboarded = await store.boolEntry(StorageKeys.app.onboardingCompleted).read();
  return switch (hasOnboarded) {
    true => .home,
    _ => .welcome,
  };
}

/// Creates the flat [GoRouter] configuration for `welcome`, `home`, and `settings`.
GoRouter createRouter({required ArcaRoute initialRoute}) => GoRouter(
  initialLocation: initialRoute.path,
  routes: [
    GoRoute(
      path: ArcaRoute.welcome.path,
      builder: (context, _) {
        final kvStore = CircuitProvider.of(context).get<KeyValueStorage>();
        return WelcomeScreen(
          onStart: () => _completeOnboarding(context, kvStore),
          onSkip: () => _completeOnboarding(context, kvStore),
        );
      },
    ),
    GoRoute(
      path: ArcaRoute.home.path,
      builder: (context, _) => SafeArea(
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
                  onTap: () => context.push(ArcaRoute.settings.path),
                  child: GestureDetector(
                    onTap: () => context.push(ArcaRoute.settings.path),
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
    ),
    GoRoute(
      path: ArcaRoute.settings.path,
      builder: (context, _) {
        final kvStore = CircuitProvider.of(context).get<KeyValueStorage>();
        return SettingsScreen(
          store: kvStore,
          onBack: () => context.pop(),
          onResetSuccess: () => context.go(ArcaRoute.welcome.path),
        );
      },
    ),
  ],
);

Future<void> _completeOnboarding(BuildContext context, KeyValueStorage store) async {
  await store.boolEntry(StorageKeys.app.onboardingCompleted).write(true);
  if (context.mounted) {
    context.go(ArcaRoute.home.path);
  }
}
