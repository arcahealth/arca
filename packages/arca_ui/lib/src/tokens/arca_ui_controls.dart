import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Controls how much motion `arca_ui` widgets apply.
enum ArcaMotionIntensity {
  /// Disables transitions, scale effects, and ambient animations.
  off,

  /// Shortens transition durations, dampens scale, and disables ambient loops.
  reduced,

  /// Full design-system motion, transitions, and ambient indicators.
  full,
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
  static ArcaMotionIntensity animationIntensity = .full;

  /// Resets all control flags to their default values.
  static void reset() {
    enableHapticFeedback = true;
    enableAnimations = true;
    animationIntensity = .full;
  }

  /// Whether the host OS currently requests reduced or disabled animations.
  static bool isSystemReducedMotion([BuildContext? context]) {
    if (context != null) {
      final mediaDisable = MediaQuery.maybeDisableAnimationsOf(context);
      if (mediaDisable != null) return mediaDisable;
    }
    return PlatformDispatcher.instance.accessibilityFeatures.disableAnimations;
  }

  /// Resolves the effective [ArcaMotionIntensity] for [context].
  static ArcaMotionIntensity resolveMotionIntensity([BuildContext? context]) {
    if (!enableAnimations || animationIntensity == .off) {
      return .off;
    }
    if (isSystemReducedMotion(context)) {
      return .off;
    }
    return animationIntensity;
  }

  /// Whether animations are effectively enabled for [context].
  static bool animationsEnabled([BuildContext? context]) => resolveMotionIntensity(context) != .off;

  /// Scales [base] duration according to the effective motion intensity.
  static Duration resolveDuration(Duration base, [BuildContext? context]) => switch (resolveMotionIntensity(context)) {
    .off => Duration.zero,
    .reduced => Duration(microseconds: (base.inMicroseconds * 0.5).round()),
    .full => base,
  };

  /// Scales a target press/hover [scale] factor toward `1.0` when motion is reduced or off.
  static double resolveScale(double scale, [BuildContext? context]) => switch (resolveMotionIntensity(context)) {
    .off => 1.0,
    .reduced => 1.0 + (scale - 1.0) * 0.5,
    .full => scale,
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
