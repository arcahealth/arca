import 'package:arca/app/di/di.dart';
import 'package:arca/app/app_storage.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppStorage', () {
    test('scopes onboardingCompleted under app and caches the entry handle', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final appStorage = AppStorage(store);

      final first = appStorage.onboardingCompleted;
      final second = appStorage.onboardingCompleted;

      expect(identical(first, second), isTrue);
      expect(first.key, 'app.onboarding_completed');
      expect(await first.read(), isNull);

      await first.write(true);
      expect(await store.boolEntry('app.onboarding_completed').read(), isTrue);
    });

    test('createRootCircuitWires exposes AppStorage in Circuit', () async {
      final store = InMemoryKeyValueStorage();
      final initialAppStorage = AppStorage(store);
      final circuit = await Circuit.build(
        createRootCircuitWires(
          appStorage: initialAppStorage,
          storage: store,
          supportDirPath: '',
        ),
      );
      addTearDown(circuit.dispose);

      final resolved = circuit.get<AppStorage>();
      expect(identical(resolved, initialAppStorage), isTrue);
      await resolved.onboardingCompleted.write(true);
      expect(await store.boolEntry('app.onboarding_completed').read(), isTrue);
    });
  });
}
