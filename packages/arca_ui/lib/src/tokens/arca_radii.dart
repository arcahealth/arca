import 'package:flutter/widgets.dart' show BorderRadius, Radius;

/// Soft-modern corner radius tokens for Arca.
///
/// Uses 8–12 px radii for cards and inputs, and full pill radii for badges
/// and primary capsule actions.
abstract final class ArcaRadii {
  static const double rawNone = 0.0;
  static const double rawXs = 4.0;
  static const double rawSm = 8.0;
  static const double rawMd = 12.0;
  static const double rawLg = 16.0;
  static const double rawPill = 999.0;

  static const BorderRadius none = BorderRadius.zero;
  static const BorderRadius xs = BorderRadius.all(Radius.circular(rawXs));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(rawSm));
  static const BorderRadius md = BorderRadius.all(Radius.circular(rawMd));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(rawLg));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(rawPill));
}
