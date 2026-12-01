import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final StreamController<StorageChange> _changes = StreamController<StorageChange>.broadcast();

  @override
  Stream<StorageChange> get changes => _changes.stream;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => changes.where((e) => e.key == key).map((e) => e.value as T?);

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async => null;

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async {}

  @override
  Future<void> remove(StorageKey<Object> key) async {}

  @override
  Future<void> clear(Iterable<StorageKey<Object>> keys) async {}

  @override
  Future<void> close() => _changes.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'ArcaRouter.create mounts OnboardingModule without rebuild loop and navigates',
    (tester) async {
      final store = _FakeKeyValueStore();
      final routerConfig = ArcaRouter.create(
        initialRoute: const OnboardingMount(),
      );

      await tester.pumpWidget(
        CircuitProvider(
          wires: [Wire<KeyValueStore>(() => store)],
          builder: (context, state) => switch (state) {
            CircuitReady() => WidgetsApp.router(
              color: ArcaColors.primary,
              routerConfig: routerConfig,
            ),
            _ => const SizedBox.shrink(),
          },
        ),
      );

      // Must settle cleanly without microtask infinite loop
      await tester.pumpAndSettle();

      expect(find.text('ARCA'), findsOneWidget);
      expect(
        find.text('Your medical records.\nEncrypted on your device.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Personal Identity'), findsOneWidget);
    },
  );

  testWidgets(
    'ArcaRouter navigates from DashboardMount to SettingsMount and resets back to OnboardingMount',
    (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);
      final routerConfig = ArcaRouter.create(
        initialRoute: const DashboardMount(),
      );

      await tester.pumpWidget(
        CircuitProvider(
          wires: [Wire<KeyValueStore>(() => store)],
          builder: (context, state) => switch (state) {
            CircuitReady() => WidgetsApp.router(
              color: ArcaColors.primary,
              routerConfig: routerConfig,
            ),
            _ => const SizedBox.shrink(),
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('MEASUREMENT UNITS'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Reset Onboarding'), 100);
      await tester.tap(find.text('Reset Onboarding'));
      await tester.pumpAndSettle();

      expect(find.text('ARCA'), findsOneWidget);
    },
  );
}
