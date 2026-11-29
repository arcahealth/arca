import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final StreamController<StorageKey> _changes = StreamController<StorageKey>.broadcast();

  @override
  Stream<StorageKey> get changes => _changes.stream;

  @override
  Future<bool?> getBool(StorageKey key) async => false;

  @override
  Future<void> setBool(StorageKey key, bool value) async {}

  @override
  Future<int?> getInt(StorageKey key) async => null;

  @override
  Future<void> setInt(StorageKey key, int value) async {}

  @override
  Future<double?> getDouble(StorageKey key) async => null;

  @override
  Future<void> setDouble(StorageKey key, double value) async {}

  @override
  Future<String?> getString(StorageKey key) async => null;

  @override
  Future<void> setString(StorageKey key, String value) async {}

  @override
  Future<List<String>?> getStringList(StorageKey key) async => null;

  @override
  Future<void> setStringList(StorageKey key, List<String> value) async {}

  @override
  Future<Map<String, Object?>?> getJson(StorageKey key) async => null;

  @override
  Future<void> setJson(StorageKey key, Map<String, Object?> value) async {}

  @override
  Future<void> remove(StorageKey key) async {}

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

      final startBtn = find.text('Get Started');
      expect(startBtn, findsOneWidget);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.text('Personal Identity'), findsOneWidget);
    },
  );
}
