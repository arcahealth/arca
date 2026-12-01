import 'dart:async';

import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeKeyValueStore implements KeyValueStore {
  final Map<StorageKey<Object>, Object> data = {};
  final StreamController<StorageChange> _changes = .broadcast();
  Object? getError;
  Object? setError;
  Object? removeError;

  @override
  Stream<StorageChange> get changes => _changes.stream;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => changes.where((e) => e.key == key).map((e) => e.value as T?);

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async {
    if (getError != null) throw getError!;
    return data[key] as T?;
  }

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async {
    if (setError != null) throw setError!;
    data[key] = value;
    _changes.add((key: key, value: value));
  }

  @override
  Future<void> remove(StorageKey<Object> key) async {
    if (removeError != null) throw removeError!;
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
  group('SettingsCubit', () {
    late _FakeKeyValueStore store;

    setUp(() {
      store = _FakeKeyValueStore();
    });

    tearDown(() async {
      await store.close();
    });

    blocTest<SettingsCubit, SettingsState>(
      'load emits default units when store is empty',
      build: () => SettingsCubit(
        store,
        AppStorageKeys.initialOnboardingCompleted,
      ),
      act: (cubit) => cubit.load(),
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(units: MeasurementUnits()),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'load restores persisted units from KeyValueStore',
      build: () {
        store.data[SettingsStorageKeys.weightUnit] = WeightUnit.lb.name;
        store.data[SettingsStorageKeys.temperatureUnit] = TemperatureUnit.fahrenheit.name;
        store.data[SettingsStorageKeys.glucoseUnit] = GlucoseUnit.mmolL.name;
        return SettingsCubit(
          store,
          AppStorageKeys.initialOnboardingCompleted,
        );
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(
          units: MeasurementUnits(
            weight: .lb,
            temperature: .fahrenheit,
            glucose: .mmolL,
          ),
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setWeightUnit, setTemperatureUnit, and setGlucoseUnit persist and emit updated state',
      build: () => SettingsCubit(
        store,
        AppStorageKeys.initialOnboardingCompleted,
      ),
      act: (cubit) async {
        await cubit.load();
        await cubit.setWeightUnit(.lb);
        await cubit.setTemperatureUnit(.fahrenheit);
        await cubit.setGlucoseUnit(.mmolL);
      },
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(units: MeasurementUnits()),
        const SettingsLoaded(units: MeasurementUnits(weight: .lb)),
        const SettingsLoaded(
          units: MeasurementUnits(weight: .lb, temperature: .fahrenheit),
        ),
        const SettingsLoaded(
          units: MeasurementUnits(
            weight: .lb,
            temperature: .fahrenheit,
            glucose: .mmolL,
          ),
        ),
      ],
      verify: (_) {
        expect(store.data[SettingsStorageKeys.weightUnit], WeightUnit.lb.name);
        expect(store.data[SettingsStorageKeys.temperatureUnit], TemperatureUnit.fahrenheit.name);
        expect(store.data[SettingsStorageKeys.glucoseUnit], GlucoseUnit.mmolL.name);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'resetOnboarding removes onboarding key and emits SettingsResetSuccess',
      build: () {
        store.data[AppStorageKeys.initialOnboardingCompleted] = true;
        return SettingsCubit(
          store,
          AppStorageKeys.initialOnboardingCompleted,
        );
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.resetOnboarding();
      },
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(units: MeasurementUnits()),
        const SettingsLoaded(units: MeasurementUnits(), isResetting: true),
        const SettingsResetSuccess(MeasurementUnits()),
      ],
      verify: (_) {
        expect(store.data.containsKey(AppStorageKeys.initialOnboardingCompleted), isFalse);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'load emits SettingsFailure when store throws',
      build: () {
        store.getError = StateError('Storage unavailable');
        return SettingsCubit(
          store,
          AppStorageKeys.initialOnboardingCompleted,
        );
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const SettingsLoading(),
        isA<SettingsFailure>().having((s) => s.message, 'message', contains('Storage unavailable')),
      ],
    );
  });
}
