import 'dart:ui' show Color;

import 'arca_colors.dart';

/// Physical surface reflection properties for [ChromaticBounce] containers.
///
/// Controls how far nearby [ChromaticEmitter] light sources propagate across
/// a receiving surface and how strongly its bevel and interior catch color.
class const ArcaSurfaceMaterial({
  final double falloffRadius = 44.0,
  final double reflectivity = 0.36,
  final double rimIntensity = 0.62,
  final double bevelWidth = 10.0,
  final Color? baseTint,
}) {
  /// Calm matte-ceramic surface with balanced interior wash and crisp rim catch.
  static const ArcaSurfaceMaterial frostedCeramic = ArcaSurfaceMaterial(
    falloffRadius: 36.0,
    reflectivity: 0.34,
    rimIntensity: 0.56,
    bevelWidth: 10.0,
  );

  /// Tighter bevel with stronger edge-normal reflection for elevated/active elements.
  static const ArcaSurfaceMaterial anodizedTint = ArcaSurfaceMaterial(
    falloffRadius: 28.0,
    reflectivity: 0.42,
    rimIntensity: 0.72,
    bevelWidth: 7.0,
  );

  /// Wide-field ambient diffuser for soft environmental color bleed.
  static const ArcaSurfaceMaterial softDiffuser = ArcaSurfaceMaterial(
    falloffRadius: 56.0,
    reflectivity: 0.52,
    rimIntensity: 0.46,
    bevelWidth: 14.0,
  );

  /// Unified default surface tuned for cards, bars, pills, and modal sheets.
  static const ArcaSurfaceMaterial chromeBar = ArcaSurfaceMaterial(
    falloffRadius: 44.0,
    reflectivity: 0.36,
    rimIntensity: 0.62,
    bevelWidth: 10.0,
  );

  /// Compact pill surface tuned for buttons, badges, and segmented thumbs.
  static const ArcaSurfaceMaterial interactivePill = ArcaSurfaceMaterial(
    falloffRadius: 26.0,
    reflectivity: 0.30,
    rimIntensity: 0.58,
    bevelWidth: 6.0,
  );

  /// Resolves the base surface tint against [colors] when [baseTint] is unset.
  Color resolveBaseTint(ArcaColorScheme colors) =>
      baseTint ?? (colors.brightness == .dark ? colors.surfaceElevated : colors.surface);

  /// Returns a copy with selectively overridden reflection properties.
  ArcaSurfaceMaterial copyWith({
    double? falloffRadius,
    double? reflectivity,
    double? rimIntensity,
    double? bevelWidth,
    Color? baseTint,
  }) => ArcaSurfaceMaterial(
    falloffRadius: falloffRadius ?? this.falloffRadius,
    reflectivity: reflectivity ?? this.reflectivity,
    rimIntensity: rimIntensity ?? this.rimIntensity,
    bevelWidth: bevelWidth ?? this.bevelWidth,
    baseTint: baseTint ?? this.baseTint,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ArcaSurfaceMaterial &&
          falloffRadius == other.falloffRadius &&
          reflectivity == other.reflectivity &&
          rimIntensity == other.rimIntensity &&
          bevelWidth == other.bevelWidth &&
          baseTint == other.baseTint;

  @override
  int get hashCode => Object.hash(
    falloffRadius,
    reflectivity,
    rimIntensity,
    bevelWidth,
    baseTint,
  );
}
