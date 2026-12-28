import 'package:arca/app/router/router.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

/// Composition root for Arca.
///
/// Injects core dependencies at the application edge via [CircuitProvider].
final class const ArcaApp({
  required final KaiselRouterConfig<ArcaRoute> routerConfig,
  required final List<CircuitWire> wires,
  super.key,
}) extends StatelessWidget {
  static Widget _fallbackApp(Widget home) => WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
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
          const Center(child: Text('Arca')),
        ),
        CircuitReady() => WidgetsApp.router(
          color: const Color(0xFF000000),
          routerConfig: routerConfig,
          title: 'Arca',
        ),
        CircuitFailure(:final error) => _fallbackApp(
          Center(
            key: ValueKey(error),
            child: const Text('Failed to build vault'),
          ),
        ),
      },
    );
  }
}
