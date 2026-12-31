import 'package:arca/core/storage/storage.dart';

/// Application-wide storage keys grouped by namespace.
///
/// Keys are exposed as instance getters on `const` namespace objects rather
/// than `static` fields so call sites can use `StorageKeys.<scope>.<key>.key`.
/// String literals are canonicalized at compile time (no allocation per read),
/// though getters cannot be used inside `const` expressions.
abstract final class StorageKeys {
  /// Keys for app-level lifecycle and startup state.
  static const app = _AppStorageKeys();
}

final class const _AppStorageKeys() {
  /// Whether initial onboarding has been completed.
  StorageKey<bool> get onboardingCompleted => const .new('onboarding_completed');
}

/// Zero-cost typed key descriptor for a [KeyValueStorageEntry].
extension type const StorageKey<T extends Object>(String key);
