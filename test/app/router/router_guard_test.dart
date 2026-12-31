import 'package:arca/app/router/router.dart';
import 'package:arca/app/app_storage.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Router startup resolution', () {
    test('resolveInitialRouteFrom returns welcome when onboarding is incomplete', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final entry = AppStorage(store).onboardingCompleted;
      expect(await resolveInitialRouteFrom(entry), equals(AppRoute.welcome));
    });

    test('resolveInitialRouteFrom returns home when onboarding is complete', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final entry = AppStorage(store).onboardingCompleted;
      await entry.write(true);
      expect(await resolveInitialRouteFrom(entry), equals(AppRoute.home));
    });

    test('createRouter uses provided initialRoute', () {
      final config = createRouter(initialRoute: .home);
      expect(config.routeInformationProvider.value.uri.path, equals(AppRoute.home.path));
    });
  });
}
