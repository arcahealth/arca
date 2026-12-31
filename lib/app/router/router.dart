import 'package:arca/app/app_storage.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Flat typed routes for Arca.
enum AppRoute(final String path) {
  welcome('/welcome'),
  home('/'),
  settings('/settings'),
}

/// Resolves the initial route from persisted onboarding state.
Future<AppRoute> resolveInitialRouteFrom(KeyValueStorageEntry<bool> onboardingCompleted) async {
  final hasOnboarded = await onboardingCompleted.read();
  return switch (hasOnboarded) {
    true => .home,
    _ => .welcome,
  };
}

/// Creates the flat [GoRouter] configuration for `welcome`, `home`, and `settings`.
GoRouter createRouter({required AppRoute initialRoute}) => GoRouter(
  initialLocation: initialRoute.path,
  routes: [
    GoRoute(
      path: AppRoute.welcome.path,
      builder: (context, _) {
        final appStorage = CircuitProvider.of(context).get<AppStorage>();
        final onboardingCompleted = appStorage.onboardingCompleted;

        final router = GoRouter.of(context);

        return WelcomeScreen(
          onStart: () => _completeOnboarding(router, onboardingCompleted),
          onSkip: () => _completeOnboarding(router, onboardingCompleted),
        );
      },
    ),
    GoRoute(
      path: AppRoute.home.path,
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
                  onTap: () => context.push(AppRoute.settings.path),
                  child: GestureDetector(
                    onTap: () => context.push(AppRoute.settings.path),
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
      path: AppRoute.settings.path,
      builder: (context, _) => SettingsScreen(
        onBack: () => context.pop(),
      ),
    ),
  ],
);

Future<void> _completeOnboarding(GoRouter router, KeyValueStorageEntry<bool> onboardingCompleted) async {
  await onboardingCompleted.write(true);
  router.go(AppRoute.home.path);
}
