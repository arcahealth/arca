import 'package:arca/core/storage/storage.dart';

/// Application-wide storage keys shared across root navigation and startup.
abstract final class AppStorageKeys {
  static const initialOnboardingCompleted = StorageKey<bool>(
    'arca_initial_onboarding_completed',
  );
}
