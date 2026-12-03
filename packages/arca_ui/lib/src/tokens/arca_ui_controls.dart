import 'package:flutter/services.dart';

/// Controls how much motion `arca_ui` widgets apply.
enum ArcaMotionIntensity {
  /// Disables transitions, scale effects, and ambient animations.
  off,

  /// Shortens transition durations, dampens scale, and disables ambient loops.
  reduced,

  /// Full design-system motion, transitions, and ambient indicators.
  full;

  /// Convenience getter for checking whether pulse animations should be shown.
  bool get pulseEnabled => this == .full;
}

/// Global runtime UI controls for `arca_ui` motion and haptic feedback.
///
/// App settings can mutate these fields at runtime (for example, toggling
/// haptics or motion intensity) while host OS reduced-motion settings are
/// respected automatically.
abstract final class ArcaUIControls {
  /// Whether interactive widgets trigger platform [HapticFeedback].
  static bool enableHapticFeedback = true;

  /// Master toggle for widget animations and transitions.
  static bool enableAnimations = true;

  /// Motion intensity when [enableAnimations] is `true`.
  static ArcaMotionIntensity motionIntensity = .full;

  /// Resets all control flags to their default values.
  static void reset() {
    enableHapticFeedback = true;
    enableAnimations = true;
    motionIntensity = .full;
  }

  /// Whether motions are effectively enabled.
  ///
  /// Convenience getter for inferring whether to
  /// display animations based on [enableAnimations] & [motionIntensity]
  static bool get motionsEnabled => (enableAnimations && motionIntensity != .off);

  /// Scales [base] duration according to the effective [motionIntensity].
  static Duration resolveDuration(Duration base) => switch ((enableAnimations, motionIntensity)) {
    (true, .full) => base,
    (true, .reduced) => .new(microseconds: (base.inMicroseconds * 0.5).round()),
    _ => .zero,
  };

  /// Scales a target press/hover [scale] factor toward `1.0` when [motionIntensity] is reduced or off.
  static double resolveScale(double scale) => switch ((enableAnimations, motionIntensity)) {
    (true, .full) => scale,
    (true, .reduced) => 1.0 + (scale - 1.0) * 0.5,
    _ => 1.0,
  };

  /// Triggers [HapticFeedback.selectionClick] when [enableHapticFeedback] is `true`.
  static Future<void> selectionHaptic() async {
    if (!enableHapticFeedback) return;
    await HapticFeedback.selectionClick();
  }

  /// Triggers [HapticFeedback.lightImpact] when [enableHapticFeedback] is `true`.
  static Future<void> lightImpactHaptic() async {
    if (!enableHapticFeedback) return;
    await HapticFeedback.lightImpact();
  }

  /// Triggers [HapticFeedback.mediumImpact] when [enableHapticFeedback] is `true`.
  static Future<void> mediumImpactHaptic() async {
    if (!enableHapticFeedback) return;
    await HapticFeedback.mediumImpact();
  }
}
