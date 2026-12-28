import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey<Object>, Object> data = {};
  final StreamController<StorageChange> _changes = .broadcast();

  bool get completed => (data[AppStorageKeys.initialOnboardingCompleted] as bool?) ?? false;

  @override
  Stream<StorageChange> get changes => _changes.stream;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => changes.where((e) => e.key == key).map((e) => e.value as T?);

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async => data[key] as T?;

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async {
    data[key] = value;
    _changes.add((key: key, value: value));
  }

  @override
  Future<void> remove(StorageKey<Object> key) async {
    data.remove(key);
    _changes.add((key: key, value: null));
  }

  @override
  Future<void> clear(Iterable<StorageKey<Object>> keys) async {
    for (final key in keys) {
      data.remove(key);
    }
  }

  @override
  Future<void> close() => _changes.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('navigates welcome -> home -> settings -> reset -> welcome', (tester) async {
    final store = _FakeKeyValueStore();
    addTearDown(store.close);
    final routerConfig = ArcaRouter.create(initialRoute: const .welcome());

    await tester.pumpWidget(
      CircuitProvider(
        wires: [Wire<KeyValueStore>(() => store)],
        builder: (context, state) => switch (state) {
          CircuitReady() => WidgetsApp.router(
            color: const Color(0xFF000000),
            routerConfig: routerConfig,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ARCA'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(store.completed, isTrue);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('MEASUREMENT UNITS'), findsOneWidget);

    await tester.tap(find.text('Reset Onboarding'));
    await tester.pumpAndSettle();

    expect(store.completed, isFalse);
    expect(find.text('ARCA'), findsOneWidget);
  });

  testWidgets('welcome skip persists onboarding and opens home', (tester) async {
    final store = _FakeKeyValueStore();
    addTearDown(store.close);
    final routerConfig = ArcaRouter.create(initialRoute: const .welcome());

    await tester.pumpWidget(
      CircuitProvider(
        wires: [Wire<KeyValueStore>(() => store)],
        builder: (context, state) => switch (state) {
          CircuitReady() => WidgetsApp.router(
            color: const Color(0xFF000000),
            routerConfig: routerConfig,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip Setup'));
    await tester.pumpAndSettle();

    expect(store.completed, isTrue);
    expect(find.text('Home'), findsOneWidget);
  });
}
