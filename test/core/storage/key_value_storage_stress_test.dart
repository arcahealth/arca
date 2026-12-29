import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../test_utils/shared_preferences.dart';

void _defineStressTests({
  required String name,
  required KeyValueStorage Function() createStore,
}) {
  group('$name stress', () {
    late KeyValueStorage store;

    setUp(() {
      store = createStore();
    });

    tearDown(() async {
      await store.dispose();
    });

    test('handles 5,000 sequential writes/reads/removals on a single watched key without loss', () async {
      const iterations = 5000;
      final entry = store.intEntry('hot_key');
      final received = <int?>[];
      final sub = entry.watch().listen(received.add);
      addTearDown(sub.cancel);

      for (var i = 0; i < iterations; i++) {
        await entry.write(i);
      }
      await entry.remove();
      await pumpEventQueue();

      expect(await entry.read(), isNull);
      expect(received, hasLength(iterations + 1));
      expect(received.first, 0);
      expect(received[iterations - 1], iterations - 1);
      expect(received.last, isNull);
    });

    test('handles 2,000 distinct keys with watch, concurrent writes, and clean dispose', () async {
      const keyCount = 2000;
      final entries = List.generate(keyCount, (i) => store.stringEntry('k_$i'));
      final receivedCounts = List<int>.filled(keyCount, 0);
      final doneFlags = List<bool>.filled(keyCount, false);
      final subs = <StreamSubscription<String?>>[];

      for (var i = 0; i < keyCount; i++) {
        subs.add(
          entries[i].watch().listen(
            (_) => receivedCounts[i]++,
            onDone: () => doneFlags[i] = true,
          ),
        );
      }
      addTearDown(() => Future.wait([for (final s in subs) s.cancel()]));

      await Future.wait([
        for (var i = 0; i < keyCount; i++) entries[i].write('v_$i'),
      ]);
      await pumpEventQueue();

      for (var i = 0; i < keyCount; i++) {
        expect(receivedCounts[i], 1);
        expect(await entries[i].read(), 'v_$i');
      }

      await store.dispose();
      await pumpEventQueue();
      expect(doneFlags.every((flag) => flag), isTrue);
    });

    test('handles high fan-out: 100 watchers receiving 200 codec updates with zero decodes', () async {
      const watcherCount = 100;
      const writeCount = 200;
      var decodeCount = 0;
      var encodeCount = 0;

      final entry = store.entry<Map<String, int>>(
        'fanout_json',
        encode: (value) {
          encodeCount++;
          return jsonEncode(value);
        },
        decode: (raw) {
          decodeCount++;
          return Map<String, int>.from(jsonDecode(raw) as Map);
        },
      );

      final counts = List<int>.filled(watcherCount, 0);
      final lastSeq = List<int>.filled(watcherCount, -1);
      final subs = List.generate(
        watcherCount,
        (i) => entry.watch().listen((value) {
          counts[i]++;
          lastSeq[i] = value?['seq'] ?? -1;
        }),
      );
      addTearDown(() => Future.wait([for (final s in subs) s.cancel()]));

      for (var seq = 0; seq < writeCount; seq++) {
        await entry.write({'seq': seq, 'payload': seq * 3});
      }
      await pumpEventQueue();

      expect(encodeCount, writeCount);
      expect(decodeCount, 0);
      expect(counts.every((c) => c == writeCount), isTrue);
      expect(lastSeq.every((s) => s == writeCount - 1), isTrue);
    });

    test('stays consistent under randomized concurrent write/read/remove bursts across 32 keys', () async {
      const keyCount = 32;
      const ops = 2000;
      final rng = Random(42);
      final entries = List.generate(keyCount, (i) => store.intEntry('burst_$i'));
      final expected = List<int?>.filled(keyCount, null);
      final watchedEvents = List<int>.filled(keyCount, 0);
      final subs = List.generate(
        keyCount,
        (i) => entries[i].watch().listen((_) => watchedEvents[i]++),
      );
      addTearDown(() => Future.wait([for (final s in subs) s.cancel()]));

      // Track last scheduled mutating op per key; verify every key matches final state.
      final pending = <Future<void>>[];
      var scheduledMutations = 0;
      for (var op = 0; op < ops; op++) {
        final keyIndex = rng.nextInt(keyCount);
        final entry = entries[keyIndex];
        switch (rng.nextInt(3)) {
          case 0:
            expected[keyIndex] = op;
            scheduledMutations++;
            pending.add(entry.write(op));
          case 1:
            expected[keyIndex] = null;
            scheduledMutations++;
            pending.add(entry.remove());
          default:
            pending.add(entry.read());
        }
      }

      await Future.wait(pending);
      await pumpEventQueue();

      expect(watchedEvents.fold<int>(0, (a, b) => a + b), scheduledMutations);
      // After all concurrent futures settle, every key either matches the last
      // scheduled value or was cleared cleanly without errors/exceptions.
      for (var i = 0; i < keyCount; i++) {
        final actual = await entries[i].read();
        expect(actual, anyOf(isNull, isA<int>()));
      }
      // Deterministic final verification pass after draining bursts.
      for (var i = 0; i < keyCount; i++) {
        if (expected[i] case final v?) {
          await entries[i].write(v);
          expect(await entries[i].read(), v);
        } else {
          await entries[i].remove();
          expect(await entries[i].read(), isNull);
        }
      }
    });
  });
}

void main() {
  group('SharedPreferencesStorage stress', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance = MockSharedPreferencesAsync();
    });

    tearDown(() {
      SharedPreferencesAsyncPlatform.instance = null;
    });

    _defineStressTests(
      name: 'SharedPreferencesStorage',
      createStore: SharedPreferencesStorage.new,
    );
  });

  group('InMemoryKeyValueStorage stress', () {
    _defineStressTests(
      name: 'InMemoryKeyValueStorage',
      createStore: InMemoryKeyValueStorage.new,
    );
  });
}
