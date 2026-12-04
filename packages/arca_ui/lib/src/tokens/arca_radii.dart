import 'package:flutter/widgets.dart' show BorderRadius, Radius;

/// Soft-modern corner radius tokens for Arca.
///
/// Uses 16–24 px radii for cards, inputs, and sheets, and full pill radii for
/// badges, icon buttons, and capsule actions.
abstract final class ArcaRadii {
  static const double rawNone = 0.0;
  static const double rawXs = 6.0;
  static const double rawSm = 10.0;
  static const double rawMd = 16.0;
  static const double rawLg = 24.0;
  static const double rawXl = 28.0;
  static const double rawPill = 999.0;

  static const BorderRadius none = BorderRadius.zero;
  static const BorderRadius xs = BorderRadius.all(Radius.circular(rawXs));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(rawSm));
  static const BorderRadius md = BorderRadius.all(Radius.circular(rawMd));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(rawLg));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(rawXl));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(rawPill));
}
