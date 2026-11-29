import 'package:arca/app/app.dart';
import 'package:arca/app/router/router.dart';
import 'package:arca/core/onboarding/repositories/onboarding_repository.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    CircuitRegistry.instance.registerVmServiceExtensions();
  }

  final onboardingRepo = SharedPrefsOnboardingRepository();
  final initialRoute = await ArcaRouter.resolveInitialRoute(onboardingRepo);
  final routerConfig = ArcaRouter.create(onboardingRepo, initial: initialRoute);

  runApp(ArcaApp(routerConfig: routerConfig));
}
