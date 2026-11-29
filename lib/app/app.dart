import 'package:arca/app/di/di.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

import 'package:arca/app/router/router.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/onboarding/repositories/onboarding_repository.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';

/// Composition root for Arca.
///
/// Injects core dependencies at the application edge via [CircuitProvider]
/// and owns top-level router configuration.
final class const ArcaApp({
  super.key,
  final List<CircuitWire> wires = const [],
  final KaiselRouterConfig<ArcaRoute>? routerConfig,
  final OnboardingRepository? onboardingRepo,
}) extends StatefulWidget {
  @override
  State<ArcaApp> createState() => _ArcaAppState();
}

final class _ArcaAppState extends State<ArcaApp> {
  late final OnboardingRepository _onboardingRepo = widget.onboardingRepo ?? SharedPrefsOnboardingRepository();
  ArcaRoute? _initialRoute;
  KaiselRouterConfig<ArcaRoute>? _routerConfig;

  @override
  void initState() {
    super.initState();
    if (widget.routerConfig == null) {
      ArcaRouter.resolveInitialRoute(_onboardingRepo).then((route) {
        if (mounted) {
          setState(() => _initialRoute = route);
        }
      });
    }
  }

  KaiselRouterConfig<ArcaRoute> _resolveRouterConfig() =>
      _routerConfig ??= widget.routerConfig ?? ArcaRouter.create(_onboardingRepo, initial: _initialRoute!);

  static Widget _fallbackApp(Widget home) => WidgetsApp(
    color: ArcaColors.primary,
    textStyle: ArcaTypography.bodyMedium,
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  );

  static Widget _splashScaffold() => _fallbackApp(
    const ArcaScaffold(
      body: Center(child: Text("Arca", style: ArcaTypography.display)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final effectiveWires = widget.wires.isNotEmpty ? widget.wires : appWires;
    final hasRouterInput = widget.routerConfig != null || _initialRoute != null;

    return CircuitProvider(
      wires: effectiveWires,
      builder: (context, state) => switch (state) {
        CircuitBuilding() => _splashScaffold(),
        CircuitReady() when !hasRouterInput => _splashScaffold(),
        CircuitReady() => WidgetsApp.router(
          color: ArcaColors.primary,
          textStyle: ArcaTypography.bodyMedium,
          routerConfig: _resolveRouterConfig(),
          title: 'Arca',
        ),
        CircuitFailure(:final error) => _fallbackApp(
          ArcaScaffold(
            key: ValueKey(error),
            body: const Center(child: Text("Failed to build vault")),
          ),
        ),
      },
    );
  }
}
