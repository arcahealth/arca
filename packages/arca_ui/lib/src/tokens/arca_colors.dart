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
    background: Color(0xFFF5F3EE),
    surface: Color(0xFFFCFBF8),
    surfaceSubtle: Color(0xFFEBE8E1),
    surfaceElevated: Color(0xFFFEFDFB),
    border: Color(0xFFD1CCC2),
    borderSubtle: Color(0xFFE5E1D8),
    textPrimary: Color(0xFF1C1917),
    textSecondary: Color(0xFF57534E),
    textMuted: Color(0xFF78716C),
    textInverse: Color(0xFFFAF8F5),
    primary: Color(0xFF1D4ED8),
    primaryHover: Color(0xFF1E40AF),
    primarySubtle: Color(0xFFE8F0FE),
    onPrimary: Color(0xFFFAF8F5),
    success: Color(0xFF15803D),
    successSubtle: Color(0xFFDCFCE7),
    warning: Color(0xFFB45309),
    warningSubtle: Color(0xFFFEF3C7),
    danger: Color(0xFFB91C1C),
    dangerSubtle: Color(0xFFFEE2E2),
    info: Color(0xFF1D4ED8),
    infoSubtle: Color(0xFFDBEAFE),
  );

  static const ArcaColorScheme dark = ArcaColorScheme(
    brightness: .dark,
    background: Color(0xFF0B0E14),
    surface: Color(0xFF131722),
    surfaceSubtle: Color(0xFF1B202E),
    surfaceElevated: Color(0xFF1F2637),
    border: Color(0xFF364152),
    borderSubtle: Color(0xFF232A3B),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF94A3B8),
    textInverse: Color(0xFF0B0E14),
    primary: Color(0xFF60A5FA),
    primaryHover: Color(0xFF93C5FD),
    primarySubtle: Color(0xFF172554),
    onPrimary: Color(0xFF081226),
    success: Color(0xFF4ADE80),
    successSubtle: Color(0xFF052E16),
    warning: Color(0xFFFBBF24),
    warningSubtle: Color(0xFF451A03),
    danger: Color(0xFFF87171),
    dangerSubtle: Color(0xFF450A0A),
    info: Color(0xFF60A5FA),
    infoSubtle: Color(0xFF172554),
  );
}

/// Static fallback color tokens (defaults to [ArcaColorScheme.dark]).
///
/// Prefer `ArcaTheme.of(context)` in widgets for system-adaptive light/dark support.
abstract final class ArcaColors {
  static const Color background = Color(0xFF0B0E14);
  static const Color surface = Color(0xFF131722);
  static const Color surfaceElevated = Color(0xFF1F2637);
  static const Color surfaceSubtle = Color(0xFF1B202E);

  static const Color border = Color(0xFF364152);
  static const Color borderSubtle = Color(0xFF232A3B);

  static const Color textPrimary = Color(0xFFF3F4F6);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textInverse = Color(0xFF0B0E14);

  static const Color primary = Color(0xFF60A5FA);
  static const Color primaryHover = Color(0xFF93C5FD);
  static const Color primarySubtle = Color(0xFF172554);
  static const Color accent = Color(0xFF60A5FA);

  static const Color success = Color(0xFF4ADE80);
  static const Color successSubtle = Color(0xFF052E16);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningSubtle = Color(0xFF451A03);
  static const Color danger = Color(0xFFF87171);
  static const Color dangerSubtle = Color(0xFF450A0A);
  static const Color info = Color(0xFF60A5FA);
  static const Color infoSubtle = Color(0xFF172554);
}
