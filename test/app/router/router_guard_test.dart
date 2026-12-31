import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Router startup resolution', () {
    test('resolveInitialRouteFrom returns welcome when onboarding is incomplete', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      expect(await resolveInitialRouteFrom(store), equals(ArcaRoute.welcome));
    });

    test('resolveInitialRouteFrom returns home when onboarding is complete', () async {
      final store = InMemoryKeyValueStorage();
      await store.boolEntry(StorageKeys.app.onboardingCompleted).write(true);
      addTearDown(store.dispose);
      expect(await resolveInitialRouteFrom(store), equals(ArcaRoute.home));
    });

    test('createRouter uses provided initialRoute', () {
      final config = createRouter(initialRoute: .home);
      expect(config.routeInformationProvider.value.uri.path, equals(ArcaRoute.home.path));
    });
  });
}
