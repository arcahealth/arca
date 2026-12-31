import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

typedef _TestRecord = ({int step, String filter});

void _defineHiveContractTests({
  required String name,
  required Future<HiveStorage> Function(Directory dir, String boxName) openStore,
  required Future<void> Function(String boxName) closeBox,
}) {
  group('$name contract', () {
    late Directory tempDir;
    late String boxName;
    late HiveStorage store;
    var counter = 0;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('arca_hive_test_');
      boxName = '${name.toLowerCase().replaceAll('.', '_')}_${counter++}';
      store = await openStore(tempDir, boxName);
    });

    tearDown(() async {
      await store.dispose();
      await pumpEventQueue();
      await closeBox(boxName);
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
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

      test('stringListEntry handles empty list, empty items, Unicode, and defensive copies', () async {
        final entry = store.stringListEntry('list_key');
        expect(await entry.read(), isNull);

        await entry.write(const []);
        expect(await entry.read(), isEmpty);

        final emitted = <List<String>?>[];
        final sub = entry.watch().listen((value) {
          emitted.add(value == null ? null : List<String>.of(value));
          value?.add('mutated_by_listener');
        });
        addTearDown(sub.cancel);

        final mixed = ['', 'alpha', '', '🩺', 'beta\ngamma'];
        await entry.write(mixed);
        mixed.add('mutated_by_caller');
        await pumpEventQueue();

        final readBack = await entry.read();
        expect(readBack, equals(['', 'alpha', '', '🩺', 'beta\ngamma']));
        expect(() => readBack!.add('mutated_after_read'), throwsUnsupportedError);
        expect(
          emitted,
          equals([
            ['', 'alpha', '', '🩺', 'beta\ngamma'],
          ]),
        );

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

      test('remove on unset key succeeds without throwing', () async {
        final entry = store.stringEntry('never_set');
        final events = <String?>[];
        final sub = entry.watch().listen(events.add);
        addTearDown(sub.cancel);

        await entry.remove();
        await pumpEventQueue();

        expect(await entry.read(), isNull);
        // hive_ce's box.watch does not emit a BoxEvent when deleting a missing key.
        expect(events, isEmpty);
      });
    });

    group('watch reactivity and codec entries', () {
      test('propagates writes and removals across separate handles and throws on type mismatch', () async {
        final reader = store.boolEntry('shared_flag');
        final writer = store.boolEntry('shared_flag');
        final events = <bool?>[];
        final sub = reader.watch().listen(events.add);
        addTearDown(sub.cancel);

        await writer.write(true);
        await writer.write(false);
        await writer.remove();
        await pumpEventQueue();

        expect(events, equals(<bool?>[true, false, null]));
        expect(() => store.intEntry('shared_flag').watch(), throwsA(isA<TypeError>()));
      });

      test('entry encodes once on write and decodes once per event across subscribers', () async {
        var encodeCount = 0;
        var decodeCount = 0;

        final entry = store.entry<Map<String, Object?>>(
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

        final events1 = <Map<String, Object?>?>[];
        final events2 = <Map<String, Object?>?>[];
        final sub1 = entry.watch().listen(events1.add);
        final sub2 = entry.watch().listen(events2.add);
        addTearDown(sub1.cancel);
        addTearDown(sub2.cancel);

        await entry.write({'step': 2, 'filter': 'labs'});
        await pumpEventQueue();

        expect(encodeCount, 1);
        expect(decodeCount, 1);
        expect(
          events1,
          equals([
            {'step': 2, 'filter': 'labs'},
          ]),
        );
        expect(
          events2,
          equals([
            {'step': 2, 'filter': 'labs'},
          ]),
        );

        expect(await entry.read(), equals({'step': 2, 'filter': 'labs'}));
        expect(decodeCount, 2);
      });

      test('listEntry encodes once on write and decodes once per event across subscribers', () async {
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

        final events1 = <_TestRecord?>[];
        final events2 = <_TestRecord?>[];
        final sub1 = entry.watch().listen(events1.add);
        final sub2 = entry.watch().listen(events2.add);
        addTearDown(sub1.cancel);
        addTearDown(sub2.cancel);

        await entry.write((step: 7, filter: 'vitals'));
        await pumpEventQueue();

        expect(encodeCount, 1);
        expect(decodeCount, 1);
        expect(events1, equals([(step: 7, filter: 'vitals')]));
        expect(events2, equals([(step: 7, filter: 'vitals')]));

        expect(await entry.read(), (step: 7, filter: 'vitals'));
        expect(decodeCount, 2);
      });

      test('propagates encode and decode errors without corrupting stored values', () async {
        final valid = store.entry<String>('encode_err', encode: (v) => v, decode: (r) => r);
        await valid.write('initial');

        final failing = store.entry<String>(
          'encode_err',
          encode: (_) => throw const FormatException('bad encode'),
          decode: (r) => r,
        );
        await expectLater(failing.write('broken'), throwsFormatException);
        expect(await valid.read(), 'initial');

        await store.stringEntry('corrupt_json').write('{bad');
        final corrupt = store.entry<Map<String, Object?>>(
          'corrupt_json',
          encode: jsonEncode,
          decode: (raw) => Map<String, Object?>.from(jsonDecode(raw) as Map),
        );
        await expectLater(corrupt.read(), throwsFormatException);
      });
    });

    group('equality and dispose lifecycle', () {
      test('entries with the same key and type are equal', () {
        final a = store.stringEntry('same');
        final b = store.stringEntry('same');
        expect(a, equals(b));
        expect(a.hashCode, b.hashCode);
        expect(a, isNot(equals(store.intEntry('same'))));
        expect(a, isNot(equals(store.stringEntry('other'))));
      });

      test('dispose closes streams, flushes and closes owned box, and is idempotent', () async {
        final entry = store.stringEntry('life');
        final done = Completer<void>();
        final events = <String?>[];
        final sub = entry.watch().listen(events.add, onDone: done.complete);
        addTearDown(sub.cancel);

        await entry.write('before');
        await pumpEventQueue();

        await store.dispose();
        await done.future;

        // Second dispose is a safe no-op even after the box is closed.
        await store.dispose();

        expect(events, equals(<String?>['before']));
      });
    });
  });
}

void main() {
  _defineHiveContractTests(
    name: 'HiveStorage.openBox',
    openStore: (dir, name) {
      Hive.init(dir.path);
      return HiveStorage.openBox(name, path: dir.path);
    },
    closeBox: (name) async {
      if (Hive.isBoxOpen(name)) await Hive.box(name).close();
    },
  );

  _defineHiveContractTests(
    name: 'HiveStorage.openLazyBox',
    openStore: (dir, name) {
      Hive.init(dir.path);
      return HiveStorage.openLazyBox(name, path: dir.path);
    },
    closeBox: (name) async {
      if (Hive.isBoxOpen(name)) await Hive.lazyBox(name).close();
    },
  );

  _defineHiveContractTests(
    name: 'HiveStorage.openIsolatedBox',
    openStore: (dir, name) async {
      await IsolatedHive.init(dir.path);
      return HiveStorage.openIsolatedBox(name, path: dir.path);
    },
    closeBox: (_) => IsolatedHive.close(),
  );

  _defineHiveContractTests(
    name: 'HiveStorage.openIsolatedLazyBox',
    openStore: (dir, name) async {
      await IsolatedHive.init(dir.path);
      return HiveStorage.openIsolatedLazyBox(name, path: dir.path);
    },
    closeBox: (_) => IsolatedHive.close(),
  );

  test('watch emits direct writes and deletes made outside HiveStorage', () async {
    final dir = await Directory.systemTemp.createTemp('arca_hive_external_');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    Hive.init(dir.path);
    final box = await Hive.openBox('external_watch', path: dir.path);
    final store = HiveStorage.box(box);
    addTearDown(() async {
      await store.dispose();
      if (box.isOpen) await box.close();
    });

    final entry = store.stringEntry('k');
    final events = <String?>[];
    final sub = entry.watch().listen(events.add);
    addTearDown(sub.cancel);

    await box.put('k', 'direct');
    await box.delete('k');
    await pumpEventQueue();

    expect(events, equals(<String?>['direct', null]));
  });

  test('dispose on wrapped box closes streams while leaving caller-owned box open', () async {
    final dir = await Directory.systemTemp.createTemp('arca_hive_wrapped_');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    Hive.init(dir.path);
    final box = await Hive.openBox('wrapped_dispose', path: dir.path);
    final store = HiveStorage.box(box);
    addTearDown(() async {
      if (box.isOpen) await box.close();
    });

    final entry = store.stringEntry('k');
    final done = Completer<void>();
    final events = <String?>[];
    final sub = entry.watch().listen(events.add, onDone: done.complete);
    addTearDown(sub.cancel);

    await entry.write('before');
    await pumpEventQueue();

    await store.dispose();
    await done.future;

    expect(box.isOpen, isTrue);
    await entry.write('after');
    expect(await entry.read(), 'after');
    expect(events, equals(<String?>['before']));
  });

  test('reads stringListEntry safely after box reopen when Hive returns List<dynamic>', () async {
    final dir = await Directory.systemTemp.createTemp('arca_hive_reopen_');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    Hive.init(dir.path);
    final first = await HiveStorage.openBox('reopen_list', path: dir.path);
    await first.stringListEntry('tags').write(['alpha', 'beta']);
    await first.dispose();
    expect(Hive.isBoxOpen('reopen_list'), isFalse);

    final second = await HiveStorage.openBox('reopen_list', path: dir.path);
    addTearDown(second.dispose);

    expect(await second.stringListEntry('tags').read(), equals(['alpha', 'beta']));
  });
}
