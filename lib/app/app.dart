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
  late final KaiselRouterConfig<ArcaRoute> _routerConfig =
      widget.routerConfig ?? ArcaRouter.create(widget.onboardingRepo ?? SharedPrefsOnboardingRepository());

  static Widget _fallbackApp(Widget home) => WidgetsApp(
    color: ArcaColors.primary,
    textStyle: ArcaTypography.bodyMedium,
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  );

  @override
  Widget build(BuildContext context) {
    final effectiveWires = widget.wires.isNotEmpty ? widget.wires : appWires;

    return CircuitProvider(
      wires: effectiveWires,
      builder: (context, state) => switch (state) {
        CircuitBuilding() => _fallbackApp(
          const ArcaScaffold(
            body: Center(child: Text("Arca", style: ArcaTypography.display)),
          ),
        ),
        CircuitReady() => WidgetsApp.router(
          color: ArcaColors.primary,
          textStyle: ArcaTypography.bodyMedium,
          routerConfig: _routerConfig,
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
