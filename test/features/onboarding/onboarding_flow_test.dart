import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final class FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey<Object>, Object> _store = {};
  final StreamController<StorageChange> _changes = StreamController<StorageChange>.broadcast();

  bool get completed => (_store[AppStorageKeys.initialOnboardingCompleted] as bool?) ?? false;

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

Widget _buildOnboardingApp({required KeyValueStore store}) {
  final routerConfig = ArcaRouter.create(initialRoute: const OnboardingMount());

  return CircuitProvider(
    wires: [Wire<KeyValueStore>(() => store)],
    builder: (context, state) => switch (state) {
      CircuitReady() => WidgetsApp.router(
        color: const Color(0xFF000000),
        routerConfig: routerConfig,
      ),
      _ => const SizedBox.shrink(),
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Onboarding Flow Navigation Tests', () {
    testWidgets('navigates through manual flow with text/voice to overview and completion', (tester) async {
      final store = FakeKeyValueStore();
      addTearDown(store.close);

      await tester.pumpWidget(_buildOnboardingApp(store: store));
      await tester.pumpAndSettle();

      expect(find.text('ARCA'), findsOneWidget);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Personal Identity'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Dictate name with voice'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue to Overview'));
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);

      await tester.tap(find.text('Confirm & Create Vault'));
      await tester.pumpAndSettle();

      expect(store.completed, isTrue);
      expect(find.text('Dashboard'), findsOneWidget);
    });

    testWidgets('allows editing details from overview back to manual entry', (tester) async {
      final store = FakeKeyValueStore();
      addTearDown(store.close);

      await tester.pumpWidget(_buildOnboardingApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Dictate name with voice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to Overview'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit Details Manually'));
      await tester.pumpAndSettle();

      expect(find.text('Personal Identity'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
    });
  });
}
