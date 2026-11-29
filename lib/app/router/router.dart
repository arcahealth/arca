import 'package:arca/app/router/onboarding_routes.dart';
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

/// Static namespace configuring the root application router and codecs.
abstract final class ArcaRouter {
  /// Resolves the starting [ArcaRoute] from persisted onboarding state.
  static Future<ArcaRoute> resolveInitialRouteFrom(KeyValueStore store) async {
    final hasOnboarded = await store.getBool(.hasOnboarded);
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
      codec: codec(),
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

  /// Constructs the Codec for the entire app, consolidating the top-level and nested routes/modules.
  static KaiselConfigCodec<ArcaRoute> codec() => ConfigCodecWithModules<ArcaRoute>(
    baseCodec: const StackToConfigCodec(AppStackCodec()),
    modules: [
      const ModuleMount(
        mountRoute: OnboardingMount(),
        prefix: '/onboarding',
        codec: OnboardingModuleCodec(),
      ),
    ],
  );
}

/// Stack codec enabling deep linking and restoring multi-frame back stacks.
final class const AppStackCodec() extends KaiselStackCodec<ArcaRoute> {
  @override
  Uri encode(List<ArcaRoute> stack) {
    if (stack.isEmpty) return Uri(path: '/');

    return switch (stack.last) {
      OnboardingMount() => Uri(path: '/onboarding'),
      DashboardMount() => Uri(path: '/dashboard'),
    };
  }

  @override
  List<ArcaRoute>? decode(Uri uri) {
    final segments = uri.pathSegments;

    return switch (segments) {
      ['onboarding'] => const [OnboardingMount()],
      ['dashboard'] => const [DashboardMount()],
      _ => null,
    };
  }
}
