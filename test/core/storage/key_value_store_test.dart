import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../test_utils/shared_preferences.dart';

void main() {
  group('KeyValueStore Tests', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance = MockSharedPreferencesAsync();
    });

    tearDown(() {
      SharedPreferencesAsyncPlatform.instance = null;
    });

    test('SharedPrefsStore reads, writes, removes, and emits reactive changes', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      final emitted = <StorageKey>[];
      final sub = store.changes.listen(emitted.add);
      addTearDown(sub.cancel);

      expect(await store.getBool(.hasOnboarded), isNull);

      await store.setBool(.hasOnboarded, true);
      expect(await store.getBool(.hasOnboarded), isTrue);

      await store.remove(.hasOnboarded);
      expect(await store.getBool(.hasOnboarded), isNull);

      await pumpEventQueue();
      expect(
        emitted,
        equals(<StorageKey>[.hasOnboarded, .hasOnboarded]),
      );

      expect(
        (SharedPreferencesAsyncPlatform.instance as MockSharedPreferencesAsync).log,
        orderedEquals(<Matcher>[
          isMethodCall('getBool', arguments: [StorageKey.hasOnboarded.key]),
          isMethodCall(
            'setBool',
            arguments: [StorageKey.hasOnboarded.key, true],
          ),
          isMethodCall('getBool', arguments: [StorageKey.hasOnboarded.key]),
          isMethodCall('clear', arguments: [StorageKey.hasOnboarded.key]),
          isMethodCall('getBool', arguments: [StorageKey.hasOnboarded.key]),
        ]),
      );
    });

    test('SharedPrefsStore encodes and decodes JSON maps', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      expect(await store.getJson(.hasOnboarded), isNull);

      await store.setJson(.hasOnboarded, {'step': 2, 'filter': 'labs'});
      expect(
        await store.getJson(.hasOnboarded),
        equals({'step': 2, 'filter': 'labs'}),
      );
    });

    test('SharedPrefsStore persists values across instances', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      await store.setBool(.hasOnboarded, true);

      final raw = SharedPreferencesAsync();
      expect(await raw.getBool(StorageKey.hasOnboarded.key), isTrue);
    });
  });
}
