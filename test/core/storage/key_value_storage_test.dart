import 'dart:async';
import 'dart:convert';

import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../test_utils/shared_preferences.dart';

enum _TestUnit { kg, lb }

typedef _TestRecord = ({int step, String filter});

void _defineContractTests({
  required String name,
  required KeyValueStorage Function() createStore,
}) {
  group('$name contract', () {
    late KeyValueStorage store;

    setUp(() {
      store = createStore();
    });

    tearDown(() async {
      await store.dispose();
    });

    group('primitive round-trips and boundaries', () {
      test('boolEntry distinguishes null, false, and true across overwrite and remove', () async {
        final entry = store.boolEntry('bool_key');
        expect(entry.key, 'bool_key');
        expect(await entry.read(), isNull);

        await entry.write(false);
        expect(await entry.read(), isFalse);

        await entry.write(true);
        expect(await entry.read(), isTrue);

        await entry.remove();
        expect(await entry.read(), isNull);
      });

      test('intEntry handles zero, negatives, and 64-bit signed boundaries', () async {
        final entry = store.intEntry('int_key');
        expect(await entry.read(), isNull);

        const values = [0, -1, 1, 0x7FFFFFFFFFFFFFFF, -0x8000000000000000];
        for (final value in values) {
          await entry.write(value);
          expect(await entry.read(), value);
        }

        await entry.remove();
        expect(await entry.read(), isNull);
      });

      test('doubleEntry handles zero, negative zero, extremes, infinities, and NaN', () async {
        final entry = store.doubleEntry('double_key');
        expect(await entry.read(), isNull);

        const finiteValues = [0.0, -1.5, double.maxFinite, -double.maxFinite, double.minPositive];
        for (final value in finiteValues) {
          await entry.write(value);
          expect(await entry.read(), value);
        }

        await entry.write(-0.0);
        final negZero = await entry.read();
        expect(negZero, 0.0);
        expect(negZero!.isNegative, isTrue);

        await entry.write(double.infinity);
        expect(await entry.read(), double.infinity);

        await entry.write(double.negativeInfinity);
        expect(await entry.read(), double.negativeInfinity);

        await entry.write(double.nan);
        expect((await entry.read())!.isNaN, isTrue);

        await entry.remove();
        expect(await entry.read(), isNull);
      });

      test('stringEntry handles empty, whitespace, multiline, and Unicode strings', () async {
        final entry = store.stringEntry('string_key');
        expect(await entry.read(), isNull);

        const values = [
          '',
          '   ',
          'line1\nline2\r\n\ttab',
          '🩺 Arca — santé 日本語',
          '{"raw":true}',
        ];
        for (final value in values) {
          await entry.write(value);
          expect(await entry.read(), value);
        }

        await entry.remove();
        expect(await entry.read(), isNull);
      });

      test('stringListEntry handles empty list, empty items, Unicode, and large lists', () async {
        final entry = store.stringListEntry('list_key');
        expect(await entry.read(), isNull);

        await entry.write(const []);
        expect(await entry.read(), isEmpty);

        final mixed = ['', 'alpha', '', '🩺', 'beta\ngamma'];
        await entry.write(mixed);
        expect(await entry.read(), equals(mixed));

        final large = List.generate(1000, (i) => 'item_$i');
        await entry.write(large);
        expect(await entry.read(), equals(large));

        await entry.remove();
        expect(await entry.read(), isNull);
      });

      test('handles empty, punctuated, and Unicode keys without collisions', () async {
        const keys = ['', 'a.b.c', 'a/b/c', 'key with spaces', '键_🩺'];
        final entries = [for (final k in keys) store.stringEntry(k)];

        for (final (i, entry) in entries.indexed) {
          await entry.write('val_$i');
        }

        for (final (i, entry) in entries.indexed) {
          expect(await entry.read(), 'val_$i');
        }
      });

      test('remove on unset key succeeds without throwing and emits null to watchers', () async {
        final entry = store.stringEntry('never_set');
        final events = <String?>[];
        final sub = entry.watch().listen(events.add);
        addTearDown(sub.cancel);

        await entry.remove();
        await pumpEventQueue();

        expect(await entry.read(), isNull);
        expect(events, equals(<String?>[null]));
      });
    });

    group('watch reactivity and channel lifecycle', () {
      test('does not replay existing value on subscribe and emits future writes and removals', () async {
        final entry = store.intEntry('counter');
        await entry.write(42);

        final events = <int?>[];
        final sub = entry.watch().listen(events.add);
        addTearDown(sub.cancel);

        await pumpEventQueue();
        expect(events, isEmpty);

        await entry.write(43);
        await entry.write(44);
        await entry.remove();
        await entry.write(1);
        await pumpEventQueue();

        expect(events, equals(<int?>[43, 44, null, 1]));
      });

      test('propagates writes and removals across separate entry handles', () async {
        final reader = store.boolEntry('shared_flag');
        final writer = store.boolEntry('shared_flag');
        final remover = store.boolEntry('shared_flag');

        final events = <bool?>[];
        final sub = reader.watch().listen(events.add);
        addTearDown(sub.cancel);

        // writer and remover never call watch() on themselves.
        await writer.write(true);
        await writer.write(false);
        await remover.remove();
        await pumpEventQueue();

        expect(events, equals(<bool?>[true, false, null]));
      });

      test('supports multiple subscribers and isolates cancellations and unrelated keys', () async {
        final keyA = store.stringEntry('key_a');
        final keyB = store.stringEntry('key_b');

        final eventsA1 = <String?>[];
        final eventsA2 = <String?>[];
        final eventsB = <String?>[];

        final subA1 = keyA.watch().listen(eventsA1.add);
        final subA2 = keyA.watch().listen(eventsA2.add);
        final subB = keyB.watch().listen(eventsB.add);
        addTearDown(subA2.cancel);
        addTearDown(subB.cancel);

        await keyA.write('first');
        await keyB.write('other');
        await pumpEventQueue();

        await subA1.cancel();
        await keyA.write('second');
        await keyA.remove();
        await pumpEventQueue();

        expect(eventsA1, equals(<String?>['first']));
        expect(eventsA2, equals(<String?>['first', 'second', null]));
        expect(eventsB, equals(<String?>['other']));
      });

      test('re-subscribing after all listeners cancel receives subsequent events', () async {
        final entry = store.intEntry('resub');
        final first = <int?>[];
        final sub1 = entry.watch().listen(first.add);
        await entry.write(1);
        await pumpEventQueue();
        await sub1.cancel();

        await entry.write(2);

        final second = <int?>[];
        final sub2 = entry.watch().listen(second.add);
        addTearDown(sub2.cancel);
        await entry.write(3);
        await pumpEventQueue();

        expect(first, equals(<int?>[1]));
        expect(second, equals(<int?>[3]));
      });

      test('writing and removing unwatched keys completes cleanly', () async {
        final entry = store.stringEntry('unwatched');
        await entry.write('hello');
        await entry.write('world');
        expect(await entry.read(), 'world');
        await entry.remove();
        expect(await entry.read(), isNull);
      });

      test('throws TypeError when accessing an already-watched key with a different type', () {
        final boolSub = store.boolEntry('typed_key').watch().listen((_) {});
        addTearDown(boolSub.cancel);

        expect(
          () => store.intEntry('typed_key').watch(),
          throwsA(isA<TypeError>()),
        );
      });
    });

    group('codec-backed entry and listEntry', () {
      test('entry encodes once on write, decodes on read, and emits typed values without decoding', () async {
        var encodeCount = 0;
        var decodeCount = 0;

        KeyValueStorageEntry<Map<String, Object?>> makeEntry() => store.entry<Map<String, Object?>>(
          'json_record',
          encode: (value) {
            encodeCount++;
            return jsonEncode(value);
          },
          decode: (raw) {
            decodeCount++;
            return Map<String, Object?>.from(jsonDecode(raw) as Map);
          },
        );

        final watchedEntry = makeEntry();
        final writerEntry = makeEntry();

        expect(await watchedEntry.read(), isNull);
        expect(decodeCount, 0);

        final listener1 = <Map<String, Object?>?>[];
        final listener2 = <Map<String, Object?>?>[];
        final sub1 = watchedEntry.watch().listen(listener1.add);
        final sub2 = watchedEntry.watch().listen(listener2.add);
        addTearDown(sub1.cancel);
        addTearDown(sub2.cancel);

        await writerEntry.write({'step': 2, 'filter': 'labs'});
        await pumpEventQueue();

        expect(encodeCount, 1);
        expect(decodeCount, 0);
        expect(
          listener1,
          equals([
            {'step': 2, 'filter': 'labs'},
          ]),
        );
        expect(
          listener2,
          equals([
            {'step': 2, 'filter': 'labs'},
          ]),
        );

        final readBack = await watchedEntry.read();
        expect(readBack, equals({'step': 2, 'filter': 'labs'}));
        expect(decodeCount, 1);

        await writerEntry.remove();
        await pumpEventQueue();

        expect(listener1.last, isNull);
        expect(listener2.last, isNull);
        expect(decodeCount, 1);
      });

      test('listEntry encodes once on write, decodes on read, and emits typed values without decoding', () async {
        var encodeCount = 0;
        var decodeCount = 0;

        final entry = store.listEntry<_TestRecord>(
          'list_record',
          encode: (value) {
            encodeCount++;
            return [value.step.toString(), value.filter];
          },
          decode: (raw) {
            decodeCount++;
            return (step: int.parse(raw[0]), filter: raw[1]);
          },
        );

        expect(await entry.read(), isNull);
        expect(decodeCount, 0);

        final received1 = <_TestRecord?>[];
        final received2 = <_TestRecord?>[];
        final sub1 = entry.watch().listen(received1.add);
        final sub2 = entry.watch().listen(received2.add);
        addTearDown(sub1.cancel);
        addTearDown(sub2.cancel);

        await entry.write((step: 7, filter: 'vitals'));
        await pumpEventQueue();

        expect(encodeCount, 1);
        expect(decodeCount, 0);
        expect(received1, equals([(step: 7, filter: 'vitals')]));
        expect(received2, equals([(step: 7, filter: 'vitals')]));

        expect(await entry.read(), (step: 7, filter: 'vitals'));
        expect(decodeCount, 1);

        await entry.remove();
        await pumpEventQueue();
        expect(received1.last, isNull);
        expect(decodeCount, 1);
      });

      test('propagates encode errors without overwriting prior value or emitting', () async {
        final valid = store.entry<String>(
          'encode_err',
          encode: (v) => v,
          decode: (r) => r,
        );
        await valid.write('initial');

        final failing = store.entry<String>(
          'encode_err',
          encode: (_) => throw const FormatException('bad encode'),
          decode: (r) => r,
        );

        final events = <String?>[];
        final sub = valid.watch().listen(events.add);
        addTearDown(sub.cancel);

        await expectLater(failing.write('broken'), throwsFormatException);
        await pumpEventQueue();

        expect(await valid.read(), 'initial');
        expect(events, isEmpty);
      });

      test('propagates decode errors on read for corrupt persisted data', () async {
        await store.stringEntry('corrupt_json').write('{not valid json');

        final entry = store.entry<Map<String, Object?>>(
          'corrupt_json',
          encode: jsonEncode,
          decode: (raw) => Map<String, Object?>.from(jsonDecode(raw) as Map),
        );

        await expectLater(entry.read(), throwsFormatException);
      });

      test('propagates decode errors on listEntry read for corrupt persisted data', () async {
        await store.stringListEntry('corrupt_list').write(['not_an_int']);

        final entry = store.listEntry<int>(
          'corrupt_list',
          encode: (v) => [v.toString()],
          decode: (raw) => int.parse(raw.single),
        );

        await expectLater(entry.read(), throwsFormatException);
      });
    });

    group('equality and hashCode', () {
      test('entries with the same key and type are equal and work in Sets', () {
        final a = store.stringEntry('same');
        final b = store.stringEntry('same');
        final differentKey = store.stringEntry('other');
        final differentType = store.intEntry('same');

        expect(a, equals(b));
        expect(a.hashCode, b.hashCode);
        expect(a, isNot(equals(differentKey)));
        expect(a, isNot(equals(differentType)));

        final set = {a, b, differentKey, differentType};
        expect(set, hasLength(3));
      });

      test('codec entries with the same key and type compare equal', () {
        final a = store.entry<_TestUnit>(
          'unit',
          encode: (u) => u.name,
          decode: _TestUnit.values.byName,
        );
        final b = store.entry<_TestUnit>(
          'unit',
          encode: (u) => u.name,
          decode: _TestUnit.values.byName,
        );
        expect(a, equals(b));
        expect(a.hashCode, b.hashCode);
      });
    });

    group('dispose lifecycle', () {
      test('closes active streams, is idempotent, and allows post-dispose writes without throwing', () async {
        final entry = store.stringEntry('life');
        final done = Completer<void>();
        final events = <String?>[];
        final sub = entry.watch().listen(events.add, onDone: done.complete);
        addTearDown(sub.cancel);

        await entry.write('before');
        await pumpEventQueue();

        await store.dispose();
        await done.future;

        // Idempotent second dispose.
        await store.dispose();

        // Writes and removals after dispose must not throw on closed controllers.
        await entry.write('after');
        expect(await entry.read(), 'after');
        await entry.remove();
        expect(await entry.read(), isNull);
        expect(events, equals(<String?>['before']));
      });
    });
  });
}

void main() {
  group('SharedPreferencesStorage', () {
    late MockSharedPreferencesAsync mockPlatform;

    setUp(() {
      mockPlatform = MockSharedPreferencesAsync();
      SharedPreferencesAsyncPlatform.instance = mockPlatform;
    });

    tearDown(() {
      SharedPreferencesAsyncPlatform.instance = null;
    });

    _defineContractTests(
      name: 'SharedPreferencesStorage',
      createStore: SharedPreferencesStorage.new,
    );

    test('invokes expected SharedPreferencesAsync platform methods', () async {
      final store = SharedPreferencesStorage();
      addTearDown(store.dispose);

      final boolEntry = store.boolEntry('b');
      final intEntry = store.intEntry('i');
      final doubleEntry = store.doubleEntry('d');
      final stringEntry = store.stringEntry('s');
      final listEntry = store.stringListEntry('l');

      await boolEntry.read();
      await boolEntry.write(true);
      await intEntry.write(7);
      await doubleEntry.write(2.5);
      await stringEntry.write('ok');
      await listEntry.write(['x']);
      await boolEntry.remove();

      expect(
        mockPlatform.log,
        orderedEquals(<Matcher>[
          isMethodCall('getBool', arguments: ['b']),
          isMethodCall('setBool', arguments: ['b', true]),
          isMethodCall('setInt', arguments: ['i', 7]),
          isMethodCall('setDouble', arguments: ['d', 2.5]),
          isMethodCall('setString', arguments: ['s', 'ok']),
          isMethodCall(
            'setStringList',
            arguments: [
              'l',
              ['x'],
            ],
          ),
          isMethodCall('clear', arguments: ['b']),
        ]),
      );
    });

    test('persists across instances backed by SharedPreferencesAsync', () async {
      final first = SharedPreferencesStorage();
      final second = SharedPreferencesStorage(client: SharedPreferencesAsync());
      addTearDown(first.dispose);
      addTearDown(second.dispose);

      await first.stringEntry('persisted').write('value');
      expect(await second.stringEntry('persisted').read(), 'value');
    });

    test('isolates stream channels and dispose across distinct instances', () async {
      final a = SharedPreferencesStorage();
      final b = SharedPreferencesStorage();
      addTearDown(b.dispose);

      final eventsA = <String?>[];
      final eventsB = <String?>[];
      final doneA = Completer<void>();
      var doneB = false;

      final subA = a.stringEntry('k').watch().listen(eventsA.add, onDone: doneA.complete);
      final subB = b.stringEntry('k').watch().listen(eventsB.add, onDone: () => doneB = true);
      addTearDown(subA.cancel);
      addTearDown(subB.cancel);

      await a.stringEntry('k').write('from_a');
      await pumpEventQueue();
      expect(eventsA, equals(<String?>['from_a']));
      expect(eventsB, isEmpty);

      await a.dispose();
      await doneA.future;
      expect(doneB, isFalse);

      await b.stringEntry('k').write('from_b');
      await pumpEventQueue();
      expect(eventsB, equals(<String?>['from_b']));
    });
  });

  group('InMemoryKeyValueStorage', () {
    _defineContractTests(
      name: 'InMemoryKeyValueStorage',
      createStore: InMemoryKeyValueStorage.new,
    );

    test('copies stringListEntry values defensively on write, read, and emit', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final entry = store.stringListEntry('tags');

      final emitted = <List<String>?>[];
      final sub = entry.watch().listen((value) {
        emitted.add(value == null ? null : List<String>.of(value));
        value?.add('mutated_by_listener');
      });
      addTearDown(sub.cancel);

      final input = ['one', 'two'];
      await entry.write(input);
      input.add('mutated_by_caller');
      await pumpEventQueue();

      final readBack = await entry.read();
      expect(readBack, equals(['one', 'two']));
      expect(() => readBack!.add('mutated_after_read'), throwsUnsupportedError);

      expect(await entry.read(), equals(['one', 'two']));
      expect(
        emitted,
        equals([
          ['one', 'two'],
        ]),
      );
    });

    test('copies listEntry encoded output defensively', () async {
      final store = InMemoryKeyValueStorage();
      addTearDown(store.dispose);
      final reusable = <String>[];

      final entry = store.listEntry<String>(
        'encoded_list',
        encode: (value) {
          reusable
            ..clear()
            ..add(value);
          return reusable;
        },
        decode: (raw) => raw.single,
      );

      await entry.write('first');
      reusable[0] = 'corrupted';

      expect(await entry.read(), 'first');
    });

    test('isolates data and channels across distinct instances', () async {
      final a = InMemoryKeyValueStorage();
      final b = InMemoryKeyValueStorage();
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      final eventsB = <int?>[];
      final subB = b.intEntry('n').watch().listen(eventsB.add);
      addTearDown(subB.cancel);

      await a.intEntry('n').write(10);
      await pumpEventQueue();

      expect(await b.intEntry('n').read(), isNull);
      expect(eventsB, isEmpty);
    });

    test('dispose closes streams without clearing stored values', () async {
      final store = InMemoryKeyValueStorage();
      final entry = store.stringEntry('keep');
      await entry.write('still_here');

      final done = Completer<void>();
      final sub = entry.watch().listen((_) {}, onDone: done.complete);
      addTearDown(sub.cancel);

      await store.dispose();
      await done.future;

      expect(await entry.read(), 'still_here');
    });
  });

  group('KeyValueStorageEntryTransformer.transform', () {
    late InMemoryKeyValueStorage store;

    setUp(() {
      store = InMemoryKeyValueStorage();
    });

    tearDown(() async {
      await store.dispose();
    });

    test('preserves key, skips decode on null, converts reads/writes/watches, and shares raw updates', () async {
      var decodeCalls = 0;
      final raw = store.stringEntry('unit');
      final converted = raw.transform<_TestUnit>(
        encode: (u) => u.name,
        decode: (r) {
          decodeCalls++;
          return _TestUnit.values.byName(r);
        },
      );

      expect(converted.key, 'unit');
      expect(await converted.read(), isNull);
      expect(decodeCalls, 0);

      final watched = <_TestUnit?>[];
      final sub = converted.watch().listen(watched.add);
      addTearDown(sub.cancel);

      await converted.write(.lb);
      expect(await converted.read(), _TestUnit.lb);
      expect(await raw.read(), 'lb');

      // Writing through the raw entry notifies the converted watcher.
      await raw.write('kg');
      await converted.remove();
      await pumpEventQueue();

      expect(watched, equals(<_TestUnit?>[_TestUnit.lb, _TestUnit.kg, null]));
      // lb (read) + lb (watch) + kg (watch) = 3; null skips decode.
      expect(decodeCalls, 3);
    });

    test('supports chained convert calls', () async {
      final chained = store
          .intEntry('seconds')
          .transform<Duration>(
            encode: (d) => d.inSeconds,
            decode: (s) => Duration(seconds: s),
          )
          .transform<String>(
            encode: (text) => Duration(seconds: int.parse(text)),
            decode: (d) => '${d.inSeconds}',
          );

      await chained.write('90');
      expect(await chained.read(), '90');
      expect(await store.intEntry('seconds').read(), 90);
    });

    test('forwards decode errors as stream errors on watch', () async {
      final raw = store.stringEntry('bad_enum');
      final converted = raw.transform<_TestUnit>(
        encode: (u) => u.name,
        decode: _TestUnit.values.byName,
      );

      final errors = <Object>[];
      final sub = converted.watch().listen((_) {}, onError: errors.add);
      addTearDown(sub.cancel);

      await raw.write('invalid');
      await pumpEventQueue();

      expect(errors, hasLength(1));
      expect(errors.single, isA<ArgumentError>());
    });

    test('delegates equality and hashCode to inner entry and type parameters', () {
      final rawSame = store.stringEntry('unit');
      final rawOther = store.stringEntry('other');

      final a = rawSame.transform<_TestUnit>(encode: (u) => u.name, decode: _TestUnit.values.byName);
      final b = rawSame.transform<_TestUnit>(encode: (u) => u.name, decode: _TestUnit.values.byName);
      final differentInner = rawOther.transform<_TestUnit>(encode: (u) => u.name, decode: _TestUnit.values.byName);
      final differentTarget = rawSame.transform<int>(encode: (i) => '$i', decode: int.parse);

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(differentInner)));
      expect(a, isNot(equals(differentTarget)));
    });
  });

  group('ScopedKeyValueStorage.scoped', () {
    late InMemoryKeyValueStorage root;

    setUp(() {
      root = InMemoryKeyValueStorage();
    });

    tearDown(() async {
      await root.dispose();
    });

    test('prefixes keys with default dot separator across all entry factories', () async {
      final settings = root.scoped('app.settings');

      final boolE = settings.boolEntry('haptics');
      final intE = settings.intEntry('retries');
      final doubleE = settings.doubleEntry('scale');
      final stringE = settings.stringEntry('theme');
      final listE = settings.stringListEntry('tags');
      final codecE = settings.entry<int>('count', encode: (v) => '$v', decode: int.parse);
      final codecListE = settings.listEntry<int>('nums', encode: (v) => ['$v'], decode: (r) => int.parse(r.single));

      expect(boolE.key, 'app.settings.haptics');
      expect(intE.key, 'app.settings.retries');
      expect(doubleE.key, 'app.settings.scale');
      expect(stringE.key, 'app.settings.theme');
      expect(listE.key, 'app.settings.tags');
      expect(codecE.key, 'app.settings.count');
      expect(codecListE.key, 'app.settings.nums');

      await boolE.write(true);
      await intE.write(3);
      await doubleE.write(1.5);
      await stringE.write('dark');
      await listE.write(['a', 'b']);
      await codecE.write(9);
      await codecListE.write(4);

      expect(await root.boolEntry('app.settings.haptics').read(), isTrue);
      expect(await root.intEntry('app.settings.retries').read(), 3);
      expect(await root.doubleEntry('app.settings.scale').read(), 1.5);
      expect(await root.stringEntry('app.settings.theme').read(), 'dark');
      expect(await root.stringListEntry('app.settings.tags').read(), equals(['a', 'b']));
      expect(await root.stringEntry('app.settings.count').read(), '9');
      expect(await root.stringListEntry('app.settings.nums').read(), equals(['4']));
    });

    test('supports custom separators and nested scopes with mixed separators', () async {
      final custom = root.scoped('arca', separator: '_').scoped('settings', separator: '_');
      expect(custom.stringEntry('unit').key, 'arca_settings_unit');

      final mixed = root.scoped('app', separator: ':').scoped('theme');
      final bg = mixed.stringEntry('colors.background');
      expect(bg.key, 'app:theme.colors.background');

      await bg.write('#FFFFFF');
      expect(await root.stringEntry('app:theme.colors.background').read(), '#FFFFFF');
    });

    test('omits separator when prefix or key is empty', () {
      expect(root.scoped('').stringEntry('plain').key, 'plain');
      expect(root.scoped('app').stringEntry('').key, 'app');
      expect(root.scoped('').stringEntry('').key, '');
    });

    test('shares values, watchers, and equality with equivalent root entries', () async {
      final scopedEntry = root.scoped('app.settings').boolEntry('haptics');
      final rootEntry = root.boolEntry('app.settings.haptics');

      expect(scopedEntry, equals(rootEntry));
      expect(scopedEntry.hashCode, rootEntry.hashCode);

      final events = <bool?>[];
      final sub = scopedEntry.watch().listen(events.add);
      addTearDown(sub.cancel);

      await rootEntry.write(true);
      await rootEntry.remove();
      await pumpEventQueue();

      expect(events, equals(<bool?>[true, null]));
    });

    test('dispose on scoped view is a no-op while root dispose closes scoped streams', () async {
      final scopeA = root.scoped('a');
      final scopeB = root.scoped('b');

      final eventsA = <String?>[];
      var doneA = false;
      final subA = scopeA.stringEntry('k').watch().listen(eventsA.add, onDone: () => doneA = true);
      addTearDown(subA.cancel);

      final eventsB = <String?>[];
      final subB = scopeB.stringEntry('k').watch().listen(eventsB.add);
      addTearDown(subB.cancel);

      await scopeA.dispose();
      await scopeA.stringEntry('k').write('still_live');
      await scopeB.stringEntry('k').write('sibling_live');
      await pumpEventQueue();

      expect(doneA, isFalse);
      expect(eventsA, equals(<String?>['still_live']));
      expect(eventsB, equals(<String?>['sibling_live']));

      await root.dispose();
      await pumpEventQueue();
      expect(doneA, isTrue);
    });
  });
}
