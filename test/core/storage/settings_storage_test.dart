import 'package:arca/app/app_storage.dart';
import 'package:arca/app/di/di.dart';
import 'package:arca/core/storage/settings_storage.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SettingsStorage', () {
    test('scopes entries under settings and caches entry handles', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final settings = SettingsStorage(store);

      expect(identical(settings.themeMode, settings.themeMode), isTrue);
      expect(identical(settings.haptics, settings.haptics), isTrue);
      expect(identical(settings.reduceMotion, settings.reduceMotion), isTrue);
      expect(identical(settings.analytics, settings.analytics), isTrue);

      expect(settings.themeMode.key, 'settings.theme_mode');
      expect(settings.haptics.key, 'settings.haptics');
      expect(settings.reduceMotion.key, 'settings.reduce_motion');
      expect(settings.analytics.key, 'settings.analytics');

      await settings.themeMode.write(.dark);
      await settings.haptics.write(false);
      await settings.reduceMotion.write(true);
      await settings.analytics.write(false);

      expect(await store.stringEntry('settings.theme_mode').read(), 'dark');
      expect(await store.boolEntry('settings.haptics').read(), isFalse);
      expect(await store.boolEntry('settings.reduce_motion').read(), isTrue);
      expect(await store.boolEntry('settings.analytics').read(), isFalse);
    });

    test('themeMode falls back to system for unknown stored values', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final settings = SettingsStorage(store);

      await store.stringEntry('settings.theme_mode').write('sepia');

      expect(await settings.themeMode.read(), AppThemeMode.system);
    });

    test('createRootCircuitWires exposes SettingsStorage in Circuit', () async {
      final store = InMemoryKeyValueStorage();
      final circuit = await Circuit.build(
        createRootCircuitWires(
          appStorage: AppStorage(store),
          storage: store,
          supportDirPath: '',
        ),
      );
      addTearDown(circuit.dispose);

      final resolved = circuit.get<SettingsStorage>();
      await resolved.reduceMotion.write(true);
      expect(await store.boolEntry('settings.reduce_motion').read(), isTrue);
    });
  });
}
