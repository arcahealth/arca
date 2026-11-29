import 'dart:async';

import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';

import 'package:arca/app/router/onboarding_routes.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';

final class FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey, Object> _store = {};
  final StreamController<StorageKey> _changes = StreamController<StorageKey>.broadcast();

  bool get completed => (_store[StorageKey.hasOnboarded] as bool?) ?? false;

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

Widget _buildOnboardingApp({
  required KeyValueStore store,
}) {
  const module = OnboardingModule();

  final routerConfig = KaiselRouterConfig<OnboardingRoute>(
    initial: const OnboardingRoute.welcome(),
    builder: module.buildPage,
  );

  return CircuitProvider(
    wires: [Wire<KeyValueStore>(() => store)],
    builder: (context, state) => switch (state) {
      CircuitReady() => WidgetsApp.router(
        color: ArcaColors.primary,
        routerConfig: routerConfig,
      ),
      _ => const SizedBox.shrink(),
    },
  );
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Onboarding Flow Navigation Tests', () {
    testWidgets('navigates through manual flow with text/voice to overview and completion', (tester) async {
      _setViewport(tester);
      final store = FakeKeyValueStore();

      await tester.pumpWidget(
        _buildOnboardingApp(store: store),
      );
      await tester.pumpAndSettle();

      // Screen 1: Welcome Screen
      expect(find.text('ARCA'), findsOneWidget);
      expect(find.text('Your medical records.\nEncrypted on your device.'), findsOneWidget);
      final startBtn = find.text('Get Started');
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      // Screen 2: User Name Screen (Information gathering)
      expect(find.text('Personal Identity'), findsOneWidget);
      final micFinder = find.bySemanticsLabel('Dictate name with voice');
      await tester.ensureVisible(micFinder);
      await tester.tap(micFinder);
      await tester.pumpAndSettle();

      final continueBtn = find.text('Continue to Overview');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Screen 3: Overview Screen
      expect(find.text('Profile Overview'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);

      final confirmBtn = find.text('Confirm & Create Vault');
      await tester.ensureVisible(confirmBtn);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(store.completed, isTrue);
    });

    testWidgets('allows editing details from overview back to manual entry', (tester) async {
      _setViewport(tester);
      final store = FakeKeyValueStore();

      await tester.pumpWidget(_buildOnboardingApp(store: store));
      await tester.pumpAndSettle();

      // Welcome -> UserName -> Overview
      final startBtn = find.text('Get Started');
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      final micFinder = find.bySemanticsLabel('Dictate name with voice');
      await tester.ensureVisible(micFinder);
      await tester.tap(micFinder);
      await tester.pumpAndSettle();

      final continueBtn = find.text('Continue to Overview');
      await tester.ensureVisible(continueBtn);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('Profile Overview'), findsOneWidget);

      // Tap Edit Details Manually
      final editBtn = find.text('Edit Details Manually');
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      // Should open manual entry with prefilled name
      expect(find.text('Personal Identity'), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
    });
  });
}
