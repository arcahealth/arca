import 'package:arca/core/storage/storage.dart';

/// Persistence keys for the Settings feature.
enum SettingsStorageKey(final StorageKey<String> storageKey) {
  weightUnit(StorageKey<String>('arca_settings_weight_unit')),
  temperatureUnit(StorageKey<String>('arca_settings_temperature_unit')),
  glucoseUnit(StorageKey<String>('arca_settings_glucose_unit')),
  appVersion(StorageKey<String>('arca_app_version')),
}
