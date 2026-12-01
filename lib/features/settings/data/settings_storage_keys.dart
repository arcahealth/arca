import 'package:arca/core/storage/storage.dart';

/// Persistence keys for the Settings feature.
enum SettingsStorageKey(final StorageKey<String> storageKey) {
  weightUnit(.new('arca_settings_weight_unit')),
  temperatureUnit(.new('arca_settings_temperature_unit')),
  glucoseUnit(.new('arca_settings_glucose_unit')),
  appVersion(.new('arca_app_version')),
}
