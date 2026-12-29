import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:arca/app/storage/app_storage_keys.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/data/settings_storage_keys.dart';
import 'package:arca/features/settings/models/measurement_units.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// States emitted by [SettingsCubit].
sealed class const SettingsState();

final class const SettingsLoading() extends SettingsState;

@overrideEquality
final class const SettingsLoaded({
  required final MeasurementUnits units,
  final String appVersion = '—',
  final bool isResetting = false,
  final String? errorMessage,
}) extends SettingsState {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsLoaded &&
          units == other.units &&
          appVersion == other.appVersion &&
          isResetting == other.isResetting &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(units, appVersion, isResetting, errorMessage);
}

@overrideEquality
final class const SettingsResetSuccess(
  final MeasurementUnits units, {
  final String appVersion = '—',
}) extends SettingsState {
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SettingsResetSuccess && units == other.units && appVersion == other.appVersion;

  @override
  int get hashCode => Object.hash(units, appVersion);
}

@overrideEquality
final class const SettingsFailure(final String message) extends SettingsState {
  @override
  bool operator ==(Object other) => identical(this, other) || other is SettingsFailure && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

extension _EnumByNameOrX<T extends Enum> on Iterable<T> {
  T byNameOr(String? raw, T fallback) => firstWhereOrNull((value) => value.name == raw) ?? fallback;
}

/// Manages Settings v1 preferences and debug onboarding reset via [KeyValueStorage].
final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._store) : super(const SettingsLoading());

  final KeyValueStorage _store;

  /// Loads persisted measurement units and app version from [KeyValueStorage].
  Future<void> load() async {
    emit(const SettingsLoading());
    try {
      final results = await Future.wait([
        _store.stringEntry(SettingsStorageKey.weightUnit.key).read(),
        _store.stringEntry(SettingsStorageKey.temperatureUnit.key).read(),
        _store.stringEntry(SettingsStorageKey.glucoseUnit.key).read(),
        _store.stringEntry(SettingsStorageKey.appVersion.key).read(),
      ]);

      final units = MeasurementUnits(
        weight: WeightUnit.values.byNameOr(results[0], .kg),
        temperature: TemperatureUnit.values.byNameOr(results[1], .celsius),
        glucose: GlucoseUnit.values.byNameOr(results[2], .mgDl),
      );
      final appVersion = results[3] ?? '0.1.0+1';
      emit(SettingsLoaded(units: units, appVersion: appVersion));
    } on Object catch (error) {
      emit(SettingsFailure(error.toString()));
    }
  }

  /// Updates and persists the preferred [WeightUnit].
  Future<void> setWeightUnit(WeightUnit unit) => _updateUnit(
    key: .weightUnit,
    rawValue: unit.name,
    apply: (units) => units.copyWith(weight: unit),
  );

  /// Updates and persists the preferred [TemperatureUnit].
  Future<void> setTemperatureUnit(TemperatureUnit unit) => _updateUnit(
    key: .temperatureUnit,
    rawValue: unit.name,
    apply: (units) => units.copyWith(temperature: unit),
  );

  /// Updates and persists the preferred [GlucoseUnit].
  Future<void> setGlucoseUnit(GlucoseUnit unit) => _updateUnit(
    key: .glucoseUnit,
    rawValue: unit.name,
    apply: (units) => units.copyWith(glucose: unit),
  );

  /// Clears onboarding completion from [KeyValueStorage] in debug mode and emits [SettingsResetSuccess].
  Future<void> resetOnboarding() async {
    if (!kDebugMode) return;
    final currentUnits = _currentUnits;
    final currentVersion = _currentAppVersion;
    emit(
      SettingsLoaded(
        units: currentUnits,
        appVersion: currentVersion,
        isResetting: true,
      ),
    );
    try {
      await _store.boolEntry(AppStorageKeys.initialOnboardingCompleted).remove();
      emit(SettingsResetSuccess(currentUnits, appVersion: currentVersion));
    } on Object catch (error) {
      emit(
        SettingsLoaded(
          units: currentUnits,
          appVersion: currentVersion,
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

  String get _currentAppVersion => switch (state) {
    SettingsLoaded(:final appVersion) => appVersion,
    SettingsResetSuccess(:final appVersion) => appVersion,
    SettingsLoading() || SettingsFailure() => '0.1.0+1',
  };

  Future<void> _updateUnit({
    required SettingsStorageKey key,
    required String rawValue,
    required MeasurementUnits Function(MeasurementUnits) apply,
  }) async {
    final previousUnits = _currentUnits;
    final currentVersion = _currentAppVersion;
    final nextUnits = apply(previousUnits);
    emit(SettingsLoaded(units: nextUnits, appVersion: currentVersion));
    try {
      await _store.stringEntry(key.key).write(rawValue);
    } on Object catch (error) {
      emit(
        SettingsLoaded(
          units: previousUnits,
          appVersion: currentVersion,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
