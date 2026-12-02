import 'dart:ui' show Size;

/// Standard mock device and component viewport sizes for `@Preview` annotations.
abstract final class PreviewSizes {
  // Mobile devices
  static const Size phoneSmall = Size(320, 568);
  static const Size phone = Size(390, 844);
  static const Size phoneLarge = Size(430, 932);

  // Tablets & foldables
  static const Size tablet = Size(768, 1024);
  static const Size tabletLandscape = Size(1024, 768);

  // Desktop / wide viewports
  static const Size desktop = Size(1280, 800);

  // Component-level preview viewports
  static const Size bar = Size(390, 180);
  static const Size barCompact = Size(320, 180);
  static const Size scaffold = Size(390, 600);
}
