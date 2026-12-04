import 'dart:ui' show Brightness, Color;

/// Adaptive semantic color scheme for Arca across light and dark appearances.
class const ArcaColorScheme({
  required final Brightness brightness,
  required final Color background,
  required final Color surface,
  required final Color surfaceSubtle,
  required final Color surfaceElevated,
  required final Color border,
  required final Color borderSubtle,
  required final Color textPrimary,
  required final Color textSecondary,
  required final Color textMuted,
  required final Color textInverse,
  required final Color primary,
  required final Color primaryHover,
  required final Color primarySubtle,
  required final Color onPrimary,
  required final Color success,
  required final Color successSubtle,
  required final Color warning,
  required final Color warningSubtle,
  required final Color danger,
  required final Color dangerSubtle,
  required final Color info,
  required final Color infoSubtle,
}) {
  static const ArcaColorScheme light = ArcaColorScheme(
    brightness: .light,
    background: Color(0xFFF6F6F6),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEBEBEB),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFD4D4D8),
    borderSubtle: Color(0xFFE5E5E5),
    textPrimary: Color(0xFF161312),
    textSecondary: Color(0xFF52525B),
    textMuted: Color(0xFF71717A),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF161312),
    primaryHover: Color(0xFF2A2A2A),
    primarySubtle: Color(0xFFEEEBFC),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFFE6F4EA),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFFFEF3C7),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFFFEE2E2),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFFEEEBFC),
  );

  static const ArcaColorScheme dark = ArcaColorScheme(
    brightness: .dark,
    background: Color(0xFF0C0F14),
    surface: Color(0xFF151A23),
    surfaceSubtle: Color(0xFF1E2430),
    surfaceElevated: Color(0xFF232A38),
    border: Color(0xFF323B4B),
    borderSubtle: Color(0xFF242B38),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF8E95A2),
    textInverse: Color(0xFF161312),
    primary: Color(0xFFF4F4F5),
    primaryHover: Color(0xFFE4E4E7),
    primarySubtle: Color(0xFF1E293B),
    onPrimary: Color(0xFF161312),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFF0D2E2B),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFF451A03),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFF450A0A),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFF1E1B4B),
  );

  /// Sage-green wellness palette (light) inspired by `10c92756` / `e1c73274`.
  static const ArcaColorScheme sageLight = ArcaColorScheme(
    brightness: .light,
    background: Color(0xFFF6F6F6),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEBEBEB),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFD4D4D8),
    borderSubtle: Color(0xFFE5E5E5),
    textPrimary: Color(0xFF161312),
    textSecondary: Color(0xFF52525B),
    textMuted: Color(0xFF71717A),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF2E7D4B),
    primaryHover: Color(0xFF23633A),
    primarySubtle: Color(0xFFE6F4EA),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFFE6F4EA),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFFFEF3C7),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFFFEE2E2),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFFEEEBFC),
  );

  /// Sage-green wellness palette (dark) featuring `#7BB27E`.
  static const ArcaColorScheme sageDark = ArcaColorScheme(
    brightness: .dark,
    background: Color(0xFF0C0F14),
    surface: Color(0xFF151A23),
    surfaceSubtle: Color(0xFF1E2430),
    surfaceElevated: Color(0xFF232A38),
    border: Color(0xFF323B4B),
    borderSubtle: Color(0xFF242B38),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF8E95A2),
    textInverse: Color(0xFF161312),
    primary: Color(0xFF7BB27E),
    primaryHover: Color(0xFF93C496),
    primarySubtle: Color(0xFF132A19),
    onPrimary: Color(0xFF0E1F13),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFF132A19),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFF451A03),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFF450A0A),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFF1E1B4B),
  );

  /// Periwinkle-indigo palette (light) featuring `#624FED`.
  static const ArcaColorScheme indigoLight = ArcaColorScheme(
    brightness: .light,
    background: Color(0xFFF6F6F6),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEBEBEB),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFD4D4D8),
    borderSubtle: Color(0xFFE5E5E5),
    textPrimary: Color(0xFF161312),
    textSecondary: Color(0xFF52525B),
    textMuted: Color(0xFF71717A),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF624FED),
    primaryHover: Color(0xFF4F3CD6),
    primarySubtle: Color(0xFFEEEBFC),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFFE6F4EA),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFFFEF3C7),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFFFEE2E2),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFFEEEBFC),
  );

  /// Periwinkle-indigo palette (dark).
  static const ArcaColorScheme indigoDark = ArcaColorScheme(
    brightness: .dark,
    background: Color(0xFF0C0F14),
    surface: Color(0xFF151A23),
    surfaceSubtle: Color(0xFF1E2430),
    surfaceElevated: Color(0xFF232A38),
    border: Color(0xFF323B4B),
    borderSubtle: Color(0xFF242B38),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF8E95A2),
    textInverse: Color(0xFF161312),
    primary: Color(0xFF818CF8),
    primaryHover: Color(0xFFA5B4FC),
    primarySubtle: Color(0xFF1E1B4B),
    onPrimary: Color(0xFF0F1029),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFF0D2E2B),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFF451A03),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFF450A0A),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFF1E1B4B),
  );

  /// Clinical teal palette (light).
  static const ArcaColorScheme tealLight = ArcaColorScheme(
    brightness: .light,
    background: Color(0xFFF6F6F6),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEBEBEB),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFD4D4D8),
    borderSubtle: Color(0xFFE5E5E5),
    textPrimary: Color(0xFF161312),
    textSecondary: Color(0xFF52525B),
    textMuted: Color(0xFF71717A),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF0F766E),
    primaryHover: Color(0xFF115E59),
    primarySubtle: Color(0xFFCCFBF1),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFFE6F4EA),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFFFEF3C7),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFFFEE2E2),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFFEEEBFC),
  );

  /// Clinical teal palette (dark) inspired by `original-0b518cb9`.
  static const ArcaColorScheme tealDark = ArcaColorScheme(
    brightness: .dark,
    background: Color(0xFF0C0F14),
    surface: Color(0xFF151A23),
    surfaceSubtle: Color(0xFF1E2430),
    surfaceElevated: Color(0xFF232A38),
    border: Color(0xFF323B4B),
    borderSubtle: Color(0xFF242B38),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF8E95A2),
    textInverse: Color(0xFF161312),
    primary: Color(0xFF14B8A6),
    primaryHover: Color(0xFF2DD4BF),
    primarySubtle: Color(0xFF0D2E2B),
    onPrimary: Color(0xFF06201D),
    success: Color(0xFF238E5C),
    successSubtle: Color(0xFF0D2E2B),
    warning: Color(0xFFD97706),
    warningSubtle: Color(0xFF451A03),
    danger: Color(0xFFDC3E42),
    dangerSubtle: Color(0xFF450A0A),
    info: Color(0xFF624FED),
    infoSubtle: Color(0xFF1E1B4B),
  );
}

/// Static fallback color tokens (defaults to [ArcaColorScheme.dark]).
///
/// Prefer `ArcaTheme.of(context)` in widgets for system-adaptive light/dark support.
abstract final class ArcaColors {
  static const Color background = Color(0xFF0C0F14);
  static const Color surface = Color(0xFF151A23);
  static const Color surfaceElevated = Color(0xFF232A38);
  static const Color surfaceSubtle = Color(0xFF1E2430);

  static const Color border = Color(0xFF323B4B);
  static const Color borderSubtle = Color(0xFF242B38);

  static const Color textPrimary = Color(0xFFF4F4F5);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF8E95A2);
  static const Color textInverse = Color(0xFF161312);

  static const Color primary = Color(0xFFF4F4F5);
  static const Color primaryHover = Color(0xFFE4E4E7);
  static const Color primarySubtle = Color(0xFF1E293B);
  static const Color accent = Color(0xFF624FED);
  static const Color accentSage = Color(0xFF7BB27E);
  static const Color accentIndigo = Color(0xFF624FED);
  static const Color accentTeal = Color(0xFF14B8A6);

  static const Color success = Color(0xFF238E5C);
  static const Color successSubtle = Color(0xFF0D2E2B);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSubtle = Color(0xFF451A03);
  static const Color danger = Color(0xFFDC3E42);
  static const Color dangerSubtle = Color(0xFF450A0A);
  static const Color info = Color(0xFF624FED);
  static const Color infoSubtle = Color(0xFF1E1B4B);
}
