import 'package:arca/core/storage/storage.dart';

/// Scoped key-value handles for application-level lifecycle and startup state.
final class AppStorage(KeyValueStorage storage) {
  this : _storage = storage.scoped('app');

  final KeyValueStorage _storage;

  /// Whether initial onboarding has been completed (`app.onboarding_completed`).
  late final KeyValueStorageEntry<bool> onboardingCompleted = _storage.boolEntry('onboarding_completed');
}
