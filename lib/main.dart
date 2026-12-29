import 'package:arca/app/app.dart';
import 'package:arca/app/di/di.dart';
import 'package:arca/app/router/router.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    CircuitRegistry.instance.registerVmServiceExtensions();
  }

  final kvStore = SharedPreferencesStorage();
  final initialRoute = await ArcaRouter.resolveInitialRouteFrom(kvStore);

  runApp(
    ArcaApp(
      routerConfig: ArcaRouter.create(initialRoute: initialRoute),
      wires: createAppCircuitWires(kvStore),
    ),
  );
}
