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
      'load emits default units and fallback appVersion when store is empty',
      build: () => SettingsCubit(store),
      act: (cubit) => cubit.load(),
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(
          units: MeasurementUnits(),
          appVersion: '0.1.0+1',
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'load restores persisted units and appVersion from KeyValueStore',
      build: () {
        store.data[SettingsStorageKey.weightUnit.storageKey] = WeightUnit.lb.name;
        store.data[SettingsStorageKey.temperatureUnit.storageKey] = TemperatureUnit.fahrenheit.name;
        store.data[SettingsStorageKey.glucoseUnit.storageKey] = GlucoseUnit.mmolL.name;
        store.data[SettingsStorageKey.appVersion.storageKey] = '1.2.3+4';
        return SettingsCubit(store);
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
          appVersion: '1.2.3+4',
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setWeightUnit, setTemperatureUnit, and setGlucoseUnit persist and emit updated state',
      build: () => SettingsCubit(store),
      act: (cubit) async {
        await cubit.load();
        await cubit.setWeightUnit(.lb);
        await cubit.setTemperatureUnit(.fahrenheit);
        await cubit.setGlucoseUnit(.mmolL);
      },
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(units: MeasurementUnits(), appVersion: '0.1.0+1'),
        const SettingsLoaded(
          units: MeasurementUnits(weight: .lb),
          appVersion: '0.1.0+1',
        ),
        const SettingsLoaded(
          units: MeasurementUnits(weight: .lb, temperature: .fahrenheit),
          appVersion: '0.1.0+1',
        ),
        const SettingsLoaded(
          units: MeasurementUnits(
            weight: .lb,
            temperature: .fahrenheit,
            glucose: .mmolL,
          ),
          appVersion: '0.1.0+1',
        ),
      ],
      verify: (_) {
        expect(store.data[SettingsStorageKey.weightUnit.storageKey], WeightUnit.lb.name);
        expect(store.data[SettingsStorageKey.temperatureUnit.storageKey], TemperatureUnit.fahrenheit.name);
        expect(store.data[SettingsStorageKey.glucoseUnit.storageKey], GlucoseUnit.mmolL.name);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'resetOnboarding removes onboarding key and emits SettingsResetSuccess',
      build: () {
        store.data[AppStorageKeys.initialOnboardingCompleted] = true;
        return SettingsCubit(store);
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.resetOnboarding();
      },
      expect: () => [
        const SettingsLoading(),
        const SettingsLoaded(units: MeasurementUnits(), appVersion: '0.1.0+1'),
        const SettingsLoaded(
          units: MeasurementUnits(),
          appVersion: '0.1.0+1',
          isResetting: true,
        ),
        const SettingsResetSuccess(MeasurementUnits(), appVersion: '0.1.0+1'),
      ],
      verify: (_) {
        expect(store.data.containsKey(AppStorageKeys.initialOnboardingCompleted), isFalse);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'load emits SettingsFailure when store throws',
      build: () {
        store.getError = StateError('Storage unavailable');
        return SettingsCubit(store);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const SettingsLoading(),
        isA<SettingsFailure>().having((s) => s.message, 'message', contains('Storage unavailable')),
      ],
    );
  });
}
