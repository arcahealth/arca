import 'package:arca/app/app.dart';
import 'package:arca/app/di/di.dart';
import 'package:arca/app/router/router.dart';
import 'package:arca/app/app_storage.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_manager/path_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    CircuitRegistry.instance.registerVmServiceExtensions();
  }

  final supportDir = await PathManager.getApplicationSupportDirectory();
  final kvStorage = await HiveStorage.openBox("ddecebdea58b5f264d27f1f7909bab74", path: supportDir.path);

  final appStorage = AppStorage(kvStorage);

  final initialRoute = await resolveInitialRouteFrom(appStorage.onboardingCompleted);

  runApp(
    ArcaApp(
      routerConfig: createRouter(initialRoute: initialRoute),
      wires: createRootCircuitWires(
        appStorage: appStorage,
        storage: kvStorage,
        supportDirPath: supportDir.path,
      ),
    ),
  );
}
