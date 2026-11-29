import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../test_utils/shared_preferences.dart';

const _boolKey = StorageKey<bool>('test_bool');
const _jsonKey = StorageKey<Map<String, Object?>>('test_json');

void main() {
  group('KeyValueStore Tests', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance = MockSharedPreferencesAsync();
    });

    tearDown(() {
      SharedPreferencesAsyncPlatform.instance = null;
    });

    test('SharedPrefsStore reads, writes, removes, and emits typed reactive changes', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      final changes = <StorageChange>[];
      final watched = <bool?>[];
      final changesSub = store.changes.listen(changes.add);
      final watchSub = store.watch(_boolKey).listen(watched.add);
      addTearDown(changesSub.cancel);
      addTearDown(watchSub.cancel);

      expect(await store.get(_boolKey), isNull);

      await store.set(_boolKey, true);
      expect(await store.get(_boolKey), isTrue);

      await store.remove(_boolKey);
      expect(await store.get(_boolKey), isNull);

      await pumpEventQueue();
      expect(
        changes,
        equals(<StorageChange>[
          (key: _boolKey, value: true),
          (key: _boolKey, value: null),
        ]),
      );
      expect(watched, equals(<bool?>[true, null]));

      expect(
        (SharedPreferencesAsyncPlatform.instance as MockSharedPreferencesAsync).log,
        orderedEquals(<Matcher>[
          isMethodCall('getBool', arguments: [_boolKey.key]),
          isMethodCall('setBool', arguments: [_boolKey.key, true]),
          isMethodCall('getBool', arguments: [_boolKey.key]),
          isMethodCall('clear', arguments: [_boolKey.key]),
          isMethodCall('getBool', arguments: [_boolKey.key]),
        ]),
      );
    });

    test('SharedPrefsStore clear scopes allowList to provided keys', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      await store.set(_boolKey, true);
      await store.clear([_boolKey]);

      expect(
        (SharedPreferencesAsyncPlatform.instance as MockSharedPreferencesAsync).log.last,
        isMethodCall('clear', arguments: [_boolKey.key]),
      );
      expect(await store.get(_boolKey), isNull);
    });

    test('SharedPrefsStore encodes and decodes JSON maps', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      expect(await store.get(_jsonKey), isNull);

      await store.set(_jsonKey, {'step': 2, 'filter': 'labs'});
      expect(
        await store.get(_jsonKey),
        equals({'step': 2, 'filter': 'labs'}),
      );
    });

    test('SharedPrefsStore persists values across instances', () async {
      final KeyValueStore store = SharedPrefsStore();
      addTearDown(store.close);

      await store.set(_boolKey, true);

      final raw = SharedPreferencesAsync();
      expect(await raw.getBool(_boolKey.key), isTrue);
    });
  });
}
