import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey<Object>, Object> _store = {};
  final StreamController<StorageChange> _changes = StreamController<StorageChange>.broadcast();

  _FakeKeyValueStore({bool onboarded = false}) {
    if (onboarded) {
      _store[AppStorageKeys.initialOnboardingCompleted] = true;
    }
  }

  @override
  Stream<StorageChange> get changes => _changes.stream;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => changes.where((e) => e.key == key).map((e) => e.value as T?);

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async => _store[key] as T?;

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async {
    _store[key] = value;
    _changes.add((key: key, value: value));
  }

  @override
  Future<void> remove(StorageKey<Object> key) async {
    _store.remove(key);
    _changes.add((key: key, value: null));
  }

  @override
  Future<void> clear(Iterable<StorageKey<Object>> keys) async {
    for (final key in keys) {
      _store.remove(key);
      _changes.add((key: key, value: null));
    }
  }

  @override
  Future<void> close() => _changes.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArcaRouter startup resolution', () {
    test('resolveInitialRouteFrom returns OnboardingMount when onboarding is incomplete', () async {
      final store = _FakeKeyValueStore(onboarded: false);
      final route = await ArcaRouter.resolveInitialRouteFrom(store);

      expect(route, equals(const OnboardingMount()));
    });

    test('resolveInitialRouteFrom returns DashboardMount when onboarding is complete', () async {
      final store = _FakeKeyValueStore(onboarded: true);
      final route = await ArcaRouter.resolveInitialRouteFrom(store);

      expect(route, equals(const DashboardMount()));
    });

    test('ArcaRouter.create uses provided initialRoute', () {
      final config = ArcaRouter.create(initialRoute: const DashboardMount());

      expect(config, isNotNull);
      expect(config.router.stack, equals(const [DashboardMount()]));
    });
  });
}
