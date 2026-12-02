import 'package:flutter/widgets.dart';

import 'arca_colors.dart';

/// Provides system-adaptive [ArcaColorScheme] tokens to descendant widgets.
///
/// When no [ArcaTheme] ancestor is present, [ArcaTheme.of] resolves
/// [ArcaColorScheme.light] or [ArcaColorScheme.dark] from [MediaQuery].
class ArcaTheme extends InheritedWidget {
  const ArcaTheme({
    required this.colors,
    required super.child,
    super.key,
  });

  final ArcaColorScheme colors;

  /// Resolves the active [ArcaColorScheme] from the nearest [ArcaTheme]
  /// or falls back to the platform brightness via [MediaQuery].
  static ArcaColorScheme of(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<ArcaTheme>();
    if (inherited != null) return inherited.colors;

    final brightness = MediaQuery.maybePlatformBrightnessOf(context);
    return brightness == .dark ? ArcaColorScheme.dark : ArcaColorScheme.light;
  }

  @override
  bool updateShouldNotify(ArcaTheme oldWidget) => colors != oldWidget.colors;
}
