import 'dart:async';

import 'package:arca/app/router/router.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/design_system/arca_design_system.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';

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
  }) {
    return WidgetsApp(
      color: ArcaColors.primary,
      textStyle: ArcaTypography.bodyMedium,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: BlocProvider(
        create: (_) => SettingsCubit(store)..load(),
        child: SettingsScreen(onBack: onBack),
      ),
    );
  }

  group('SettingsScreen', () {
    testWidgets('renders measurement units, 100% On-Device privacy status, and app version from store', (tester) async {
      final store = _FakeKeyValueStore();
      store.data[SettingsStorageKey.appVersion.storageKey] = '0.2.0+5';
      addTearDown(store.close);

      await tester.pumpWidget(buildTestApp(store: store));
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
      expect(find.text('0.2.0+5'), findsOneWidget);
      expect(find.text('Reset Onboarding'), findsOneWidget);
    });

    testWidgets('selecting measurement units persists preferences in KeyValueStore', (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);

      await tester.pumpWidget(buildTestApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.text('lb'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('°F'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('mmol/L'));
      await tester.pumpAndSettle();

      expect(store.data[SettingsStorageKey.weightUnit.storageKey], WeightUnit.lb.name);
      expect(store.data[SettingsStorageKey.temperatureUnit.storageKey], TemperatureUnit.fahrenheit.name);
      expect(store.data[SettingsStorageKey.glucoseUnit.storageKey], GlucoseUnit.mmolL.name);
    });

    testWidgets('Reset Onboarding clears onboarding flag and routes to OnboardingMount', (tester) async {
      final store = _FakeKeyValueStore();
      store.data[AppStorageKeys.initialOnboardingCompleted] = true;
      addTearDown(store.close);

      final routerConfig = KaiselRouterConfig<ArcaRoute>(
        initial: const SettingsMount(),
        builder: (context, route) => switch (route) {
          SettingsMount() => BlocProvider(
            create: (_) => SettingsCubit(store)..load(),
            child: const SettingsScreen(),
          ),
          OnboardingMount() => const Center(child: Text('ONBOARDING_SCREEN')),
          DashboardMount() => const SizedBox.shrink(),
        },
      );

      await tester.pumpWidget(
        WidgetsApp.router(
          color: ArcaColors.primary,
          textStyle: ArcaTypography.bodyMedium,
          routerConfig: routerConfig,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Reset Onboarding'), 100);
      await tester.tap(find.text('Reset Onboarding'));
      await tester.pumpAndSettle();

      expect(store.data.containsKey(AppStorageKeys.initialOnboardingCompleted), isFalse);
      expect(find.text('ONBOARDING_SCREEN'), findsOneWidget);
    });

    testWidgets('Back button fires onBack callback', (tester) async {
      final store = _FakeKeyValueStore();
      addTearDown(store.close);

      var backPressed = false;
      await tester.pumpWidget(
        buildTestApp(
          store: store,
          onBack: () => backPressed = true,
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

      await tester.pumpWidget(buildTestApp(store: store, onBack: () {}));
      await tester.pumpAndSettle();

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
