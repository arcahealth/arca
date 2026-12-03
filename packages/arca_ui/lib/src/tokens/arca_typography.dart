import 'dart:ui' show FontFeature;

import 'package:flutter/widgets.dart' show FontWeight, TextStyle;

import 'arca_colors.dart';

/// Editorial serif display (`Lora`) + humanist sans-serif UI (`PlusJakartaSans`)
/// typography scale for Arca.
///
/// Uses clear size and weight steps (`32 -> 24 -> 18 -> 15 -> 13 -> 12`)
/// with natural line heights and tabular figures for clinical metrics.
abstract final class ArcaTypography {
  static const String _package = 'arca_ui';
  static const String displayFontFamily = 'Lora';
  static const String uiFontFamily = 'PlusJakartaSans';

  static const TextStyle display = TextStyle(
    package: _package,
    fontFamily: displayFontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.4,
    color: ArcaColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    package: _package,
    fontFamily: displayFontFamily,
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.2,
    color: ArcaColors.textPrimary,
  );

  static const TextStyle titleLarge = headline;

  static const TextStyle title = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: ArcaColors.textPrimary,
  );

  static const TextStyle titleMedium = title;

  /// Normal reading body text.
  static const TextStyle body = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: ArcaColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: ArcaColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: ArcaColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.1,
    color: ArcaColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.1,
    color: ArcaColors.textMuted,
  );

  static const TextStyle labelSmall = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.2,
    color: ArcaColors.textSecondary,
  );

  static const TextStyle button = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: ArcaColors.textInverse,
  );

  /// Tabular numbers for prominent clinical lab results and vitals.
  static const TextStyle metricLarge = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.4,
    fontFeatures: [FontFeature.tabularFigures()],
    color: ArcaColors.textPrimary,
  );

  /// Tabular numbers for inline clinical metrics and reference values.
  static const TextStyle metricMedium = TextStyle(
    package: _package,
    fontFamily: uiFontFamily,
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
    color: ArcaColors.textPrimary,
  );

  static const TextStyle metricValue = metricMedium;
}
