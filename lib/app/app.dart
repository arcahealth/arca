import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

import 'package:arca/app/router/router.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';

/// Composition root for Arca.
///
/// Injects core dependencies at the application edge via [CircuitProvider].
final class const ArcaApp({
  super.key,
  required final KaiselRouterConfig<ArcaRoute> routerConfig,
  required final List<CircuitWire> wires,
}) extends StatelessWidget {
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
    return CircuitProvider(
      wires: wires,
      builder: (context, state) => switch (state) {
        CircuitBuilding() => _fallbackApp(
          const ArcaScaffold(
            body: Center(child: Text("Arca", style: ArcaTypography.display)),
          ),
        ),
        CircuitReady() => WidgetsApp.router(
          color: ArcaColors.primary,
          textStyle: ArcaTypography.bodyMedium,
          routerConfig: routerConfig,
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
