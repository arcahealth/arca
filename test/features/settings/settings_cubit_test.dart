import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

final class _ThrowingKeyValueStorage(
  final KeyValueStorage _delegate, {
  required final Object readError,
}) implements KeyValueStorage {
  KeyValueStorageEntry<T> _wrap<T extends Object>(KeyValueStorageEntry<T> inner) => _ThrowingEntry(
    inner,
    readError: readError,
  );

  @override
  KeyValueStorageEntry<bool> boolEntry(String key) => _wrap(_delegate.boolEntry(key));

  @override
  KeyValueStorageEntry<int> intEntry(String key) => _wrap(_delegate.intEntry(key));

  @override
  KeyValueStorageEntry<double> doubleEntry(String key) => _wrap(_delegate.doubleEntry(key));

  @override
  KeyValueStorageEntry<String> stringEntry(String key) => _wrap(_delegate.stringEntry(key));

  @override
  KeyValueStorageEntry<List<String>> stringListEntry(String key) => _wrap(_delegate.stringListEntry(key));

  @override
  KeyValueStorageEntry<T> entry<T extends Object>(
    String key, {
    required String Function(T) encode,
    required T Function(String) decode,
  }) => _wrap(_delegate.entry(key, encode: encode, decode: decode));

  @override
  KeyValueStorageEntry<T> listEntry<T extends Object>(
    String key, {
    required List<String> Function(T) encode,
    required T Function(List<String>) decode,
  }) => _wrap(_delegate.listEntry(key, encode: encode, decode: decode));

  @override
  Future<void> dispose() => _delegate.dispose();
}

final class _ThrowingEntry<T extends Object>(
  final KeyValueStorageEntry<T> _inner, {
  required final Object readError,
}) implements KeyValueStorageEntry<T> {
  @override
  String get key => _inner.key;

  @override
  Future<T?> read() async => throw readError;

  @override
  Future<void> write(T value) => _inner.write(value);

  @override
  Future<void> remove() => _inner.remove();

  @override
  Stream<T?> watch() => _inner.watch();
}

void main() {
  group('SettingsCubit', () {
    late InMemoryKeyValueStorage store;

    setUp(() {
      store = InMemoryKeyValueStorage();
    });

    tearDown(() async {
      await store.dispose();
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
      'load restores persisted units and appVersion from KeyValueStorage',
      build: () => SettingsCubit(store),
      act: (cubit) async {
        await store.stringEntry(SettingsStorageKey.weightUnit.key).write(WeightUnit.lb.name);
        await store.stringEntry(SettingsStorageKey.temperatureUnit.key).write(TemperatureUnit.fahrenheit.name);
        await store.stringEntry(SettingsStorageKey.glucoseUnit.key).write(GlucoseUnit.mmolL.name);
        await store.stringEntry(SettingsStorageKey.appVersion.key).write('1.2.3+4');
        await cubit.load();
      },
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
      verify: (_) async {
        expect(await store.stringEntry(SettingsStorageKey.weightUnit.key).read(), WeightUnit.lb.name);
        expect(await store.stringEntry(SettingsStorageKey.temperatureUnit.key).read(), TemperatureUnit.fahrenheit.name);
        expect(await store.stringEntry(SettingsStorageKey.glucoseUnit.key).read(), GlucoseUnit.mmolL.name);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'resetOnboarding removes onboarding key and emits SettingsResetSuccess',
      build: () => SettingsCubit(store),
      act: (cubit) async {
        await store.boolEntry(AppStorageKeys.initialOnboardingCompleted).write(true);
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
      verify: (_) async {
        expect(await store.boolEntry(AppStorageKeys.initialOnboardingCompleted).read(), isNull);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'load emits SettingsFailure when store throws',
      build: () => SettingsCubit(
        _ThrowingKeyValueStorage(
          store,
          readError: StateError('Storage unavailable'),
        ),
      ),
      act: (cubit) => cubit.load(),
      expect: () => [
        const SettingsLoading(),
        isA<SettingsFailure>().having((s) => s.message, 'message', contains('Storage unavailable')),
      ],
    );
  });
}
