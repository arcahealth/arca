import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey, Object> _store = {};
  final StreamController<StorageKey> _changes = StreamController<StorageKey>.broadcast();

  _FakeKeyValueStore({bool onboarded = false}) {
    if (onboarded) {
      _store[StorageKey.hasOnboarded] = true;
    }
  }

  @override
  Stream<StorageKey> get changes => _changes.stream;

  @override
  Future<bool?> getBool(StorageKey key) async => _store[key] as bool?;

  @override
  Future<void> setBool(StorageKey key, bool value) async {
    _store[key] = value;
    _changes.add(key);
  }

  @override
  Future<int?> getInt(StorageKey key) async => _store[key] as int?;

  @override
  Future<void> setInt(StorageKey key, int value) async {
    _store[key] = value;
    _changes.add(key);
  }

  @override
  Future<double?> getDouble(StorageKey key) async => _store[key] as double?;

  @override
  Future<void> setDouble(StorageKey key, double value) async {
    _store[key] = value;
    _changes.add(key);
  }

  @override
  Future<String?> getString(StorageKey key) async => _store[key] as String?;

  @override
  Future<void> setString(StorageKey key, String value) async {
    _store[key] = value;
    _changes.add(key);
  }

  @override
  Future<List<String>?> getStringList(StorageKey key) async => _store[key] as List<String>?;

  @override
  Future<void> setStringList(StorageKey key, List<String> value) async {
    _store[key] = value;
    _changes.add(key);
  }

  @override
  Future<Map<String, Object?>?> getJson(StorageKey key) async => _store[key] as Map<String, Object?>?;

  @override
  Future<void> setJson(StorageKey key, Map<String, Object?> value) async {
    _store[key] = value;
    _changes.add(key);
  }

  @override
  Future<void> remove(StorageKey key) async {
    _store.remove(key);
    _changes.add(key);
  }

  @override
  Future<void> close() => _changes.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArcaRouter startup resolution', () {
    test('create resolves OnboardingMount when onboarding is incomplete', () async {
      final store = _FakeKeyValueStore(onboarded: false);
      final config = await ArcaRouter.create(store);

      expect(config.router.stack, equals(const [OnboardingMount()]));
    });

    test('create resolves DashboardMount when onboarding is complete', () async {
      final store = _FakeKeyValueStore(onboarded: true);
      final config = await ArcaRouter.create(store);

      expect(config.router.stack, equals(const [DashboardMount()]));
    });

    test('ArcaRouter.create uses provided initial route', () async {
      final store = _FakeKeyValueStore(onboarded: false);
      final config = await ArcaRouter.create(
        store,
        initialRoute: const DashboardMount(),
      );

      expect(config, isNotNull);
      expect(config.router.stack, equals(const [DashboardMount()]));
    });
  });
}
