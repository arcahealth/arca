import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/domain/measurement_units.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// States emitted by [SettingsCubit].
sealed class const SettingsState();

final class const SettingsLoading() extends SettingsState;

@overrideEquality
final class const SettingsLoaded({
  required final MeasurementUnits units,
  final bool isResetting = false,
  final String? errorMessage,
}) extends SettingsState {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsLoaded &&
          units == other.units &&
          isResetting == other.isResetting &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(units, isResetting, errorMessage);
}

@overrideEquality
final class const SettingsResetSuccess(final MeasurementUnits units) extends SettingsState {
  @override
  bool operator ==(Object other) => identical(this, other) || other is SettingsResetSuccess && units == other.units;

  @override
  int get hashCode => units.hashCode;
}

@overrideEquality
final class const SettingsFailure(final String message) extends SettingsState {
  @override
  bool operator ==(Object other) => identical(this, other) || other is SettingsFailure && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

/// Manages Settings v1 preferences and onboarding reset via [KeyValueStore].
final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._store,
    this._onboardingCompletedKey,
  ) : super(const SettingsLoading());

  final KeyValueStore _store;
  final StorageKey<bool> _onboardingCompletedKey;

  /// Loads persisted measurement units from [KeyValueStore].
  Future<void> load() async {
    emit(const SettingsLoading());
    try {
      final results = await Future.wait([
        _store.get(SettingsStorageKeys.weightUnit),
        _store.get(SettingsStorageKeys.temperatureUnit),
        _store.get(SettingsStorageKeys.glucoseUnit),
      ]);

      final units = MeasurementUnits(
        weight: _parseEnum(results[0], WeightUnit.values, WeightUnit.kg),
        temperature: _parseEnum(results[1], TemperatureUnit.values, TemperatureUnit.celsius),
        glucose: _parseEnum(results[2], GlucoseUnit.values, GlucoseUnit.mgDl),
      );
      emit(SettingsLoaded(units: units));
    } on Object catch (error) {
      emit(SettingsFailure(error.toString()));
    }
  }

  /// Updates and persists the preferred [WeightUnit].
  Future<void> setWeightUnit(WeightUnit unit) => _updateUnit(
    key: SettingsStorageKeys.weightUnit,
    rawValue: unit.name,
    apply: (units) => units.copyWith(weight: unit),
  );

  /// Updates and persists the preferred [TemperatureUnit].
  Future<void> setTemperatureUnit(TemperatureUnit unit) => _updateUnit(
    key: SettingsStorageKeys.temperatureUnit,
    rawValue: unit.name,
    apply: (units) => units.copyWith(temperature: unit),
  );

  /// Updates and persists the preferred [GlucoseUnit].
  Future<void> setGlucoseUnit(GlucoseUnit unit) => _updateUnit(
    key: SettingsStorageKeys.glucoseUnit,
    rawValue: unit.name,
    apply: (units) => units.copyWith(glucose: unit),
  );

  /// Clears onboarding completion from [KeyValueStore] and emits [SettingsResetSuccess].
  Future<void> resetOnboarding() async {
    final currentUnits = _currentUnits;
    emit(SettingsLoaded(units: currentUnits, isResetting: true));
    try {
      await _store.remove(_onboardingCompletedKey);
      emit(SettingsResetSuccess(currentUnits));
    } on Object catch (error) {
      emit(
        SettingsLoaded(
          units: currentUnits,
          isResetting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  MeasurementUnits get _currentUnits => switch (state) {
    SettingsLoaded(:final units) => units,
    SettingsResetSuccess(:final units) => units,
    SettingsLoading() || SettingsFailure() => const MeasurementUnits(),
  };

  Future<void> _updateUnit({
    required StorageKey<String> key,
    required String rawValue,
    required MeasurementUnits Function(MeasurementUnits) apply,
  }) async {
    final previousUnits = _currentUnits;
    final nextUnits = apply(previousUnits);
    emit(SettingsLoaded(units: nextUnits));
    try {
      await _store.set(key, rawValue);
    } on Object catch (error) {
      emit(
        SettingsLoaded(
          units: previousUnits,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  static T _parseEnum<T extends Enum>(
    String? raw,
    List<T> values,
    T fallback,
  ) {
    if (raw == null) return fallback;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }
}
