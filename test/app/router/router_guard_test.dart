import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArcaRouter startup resolution', () {
    test('resolveInitialRouteFrom returns welcome when onboarding is incomplete', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      expect(await ArcaRouter.resolveInitialRouteFrom(store), equals(const ArcaRoute.welcome()));
    });

    test('resolveInitialRouteFrom returns home when onboarding is complete', () async {
      final store = InMemoryKeyValueStorage();
      await store.boolEntry(AppStorageKeys.initialOnboardingCompleted).write(true);
      addTearDown(store.dispose);
      expect(await ArcaRouter.resolveInitialRouteFrom(store), equals(const ArcaRoute.home()));
    });

    test('ArcaRouter.create uses provided initialRoute', () {
      final config = ArcaRouter.create(initialRoute: const .home());
      expect(config.router.stack, equals(const [ArcaRoute.home()]));
    });
  });
}
