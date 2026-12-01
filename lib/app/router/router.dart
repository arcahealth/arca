import 'package:arca/app/router/onboarding_routes.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaisel/kaisel.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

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
    final onboardingModule = OnboardingModule();

    return KaiselRouterConfig<ArcaRoute>(
      initial: initialRoute,
      builder: (context, route) {
        final circuit = CircuitProvider.of(context);
        return switch (route) {
          OnboardingMount() => KaiselModuleMount(module: onboardingModule),
          DashboardMount() => ArcaScaffold(
            header: ArcaHeader(
              title: 'Arca',
              subtitle: 'Health Vault',
              trailing: ArcaButton(
                label: 'Settings',
                leadingIcon: const PhosphorIcon(PhosphorIconsBold.gear, size: 18),
                variant: .secondary,
                semanticsLabel: 'Open settings',
                onPressed: () => context.push(const ArcaRoute.settings()),
              ),
            ),
            body: const Center(
              child: Text('Dashboard'),
            ),
          ),
          SettingsMount() => BlocProvider(
            create: (_) => SettingsCubit(
              circuit.get<KeyValueStore>(),
              AppStorageKeys.initialOnboardingCompleted,
            )..load(),
            child: SettingsScreen(
              onBack: () => context.pop(),
              onResetToOnboarding: () => context.router<ArcaRoute>().set([const .onboarding()]),
            ),
          ),
        };
      },
    );
  }
}
