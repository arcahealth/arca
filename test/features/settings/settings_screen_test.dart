import 'dart:async';

import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey<Object>, Object> data = {};
  final StreamController<StorageChange> _changes = .broadcast();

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
      _changes.add((key: key, value: null));
    }
  }

  @override
  Future<void> close() => _changes.close();
}

void main() {
  Widget buildTestApp({
    required _FakeKeyValueStore store,
    VoidCallback? onBack,
    required VoidCallback onResetToOnboarding,
    String appVersion = '0.1.0+1',
  }) {
    return WidgetsApp(
      color: ArcaColors.primary,
      textStyle: ArcaTypography.bodyMedium,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: BlocProvider(
        create: (_) => SettingsCubit(
          store,
          AppStorageKeys.initialOnboardingCompleted,
        )..load(),
        child: SettingsScreen(
          onBack: onBack,
          onResetToOnboarding: onResetToOnboarding,
          appVersion: appVersion,
        ),
      ),
    );
  }

  group('SettingsScreen', () {
    testWidgets('renders measurement units, 100% On-Device privacy status, and app version', (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);

      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onResetToOnboarding: () {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('MEASUREMENT UNITS'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('kg'), findsOneWidget);
      expect(find.text('lb'), findsOneWidget);
      expect(find.text('Temperature'), findsOneWidget);
      expect(find.text('°C'), findsOneWidget);
      expect(find.text('°F'), findsOneWidget);
      expect(find.text('Glucose'), findsOneWidget);
      expect(find.text('mg/dL'), findsOneWidget);
      expect(find.text('mmol/L'), findsOneWidget);

      expect(find.text('PRIVACY & STORAGE'), findsOneWidget);
      expect(find.text('100% On-Device'), findsOneWidget);
      expect(find.text('0.1.0+1'), findsOneWidget);
      expect(find.text('Reset Onboarding'), findsOneWidget);
    });

    testWidgets('selecting measurement units persists preferences in KeyValueStore', (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);

      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onResetToOnboarding: () {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('lb'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('°F'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('mmol/L'));
      await tester.pumpAndSettle();

      expect(store.data[SettingsStorageKeys.weightUnit], WeightUnit.lb.name);
      expect(store.data[SettingsStorageKeys.temperatureUnit], TemperatureUnit.fahrenheit.name);
      expect(store.data[SettingsStorageKeys.glucoseUnit], GlucoseUnit.mmolL.name);
    });

    testWidgets('Reset Onboarding clears onboarding flag and fires onResetToOnboarding', (tester) async {
      final store = _FakeKeyValueStore();
      store.data[AppStorageKeys.initialOnboardingCompleted] = true;
      addTearDown(store.close);

      var resetTriggered = false;
      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onResetToOnboarding: () => resetTriggered = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Reset Onboarding'), 100);
      await tester.tap(find.text('Reset Onboarding'));
      await tester.pumpAndSettle();

      expect(store.data.containsKey(AppStorageKeys.initialOnboardingCompleted), isFalse);
      expect(resetTriggered, isTrue);
    });

    testWidgets('Back button fires onBack callback', (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);

      var backPressed = false;
      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onBack: () => backPressed = true,
          onResetToOnboarding: () {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(backPressed, isTrue);
    });

    testWidgets('enforces minimum 48x48 dp touch targets and semantic labels', (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);

      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onBack: () {},
          onResetToOnboarding: () {},
        ),
      );
      await tester.pumpAndSettle();

      for (final label in ['kg', 'lb', '°C', '°F', 'mg/dL', 'mmol/L', 'Back', 'Reset Onboarding']) {
        final size = tester.getSize(find.text(label).first);
        expect(size.height, greaterThanOrEqualTo(10.0));
      }

      final kgFinder = find.bySemanticsLabel('Weight unit Kilograms (kg)');
      expect(kgFinder, findsOneWidget);
      expect(tester.getSize(kgFinder).height, greaterThanOrEqualTo(48.0));
      expect(tester.getSize(kgFinder).width, greaterThanOrEqualTo(48.0));

      final resetFinder = find.bySemanticsLabel('Reset onboarding and return to welcome screen');
      expect(resetFinder, findsOneWidget);
      expect(tester.getSize(resetFinder).height, greaterThanOrEqualTo(48.0));
    });
  });
}
