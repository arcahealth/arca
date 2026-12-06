import 'package:flutter/widgets.dart';

import 'package:arca_ui/src/tokens/tokens.dart';
import 'package:arca_ui/src/widgets/chromatic_bounce.dart';

enum ArcaBadgeVariant { normal, warning, critical, info, neutral }

/// Clinical status pill badge with live animated status indicator.
class const ArcaBadge({
  required final String label,
  super.key,
  final ArcaBadgeVariant variant = .neutral,
  final bool showDot = true,
  final bool pulse = true,
  final Widget? leadingIcon,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
  final String? semanticsLabel,
}) extends StatelessWidget {
  (Color bg, Color fg) _resolveColors(ArcaColorScheme colors) {
    return switch (variant) {
      .normal => (
        colors.successSubtle,
        colors.success,
      ),
      .warning => (
        colors.warningSubtle,
        colors.warning,
      ),
      .critical => (
        colors.dangerSubtle,
        colors.danger,
      ),
      .info => (
        colors.infoSubtle,
        colors.info,
      ),
      .neutral => (
        colors.surfaceSubtle,
        colors.textSecondary,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final (bg, fg) = _resolveColors(colors);

    return Semantics(
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: ChromaticBounce(
        material: material,
        mode: bounceMode ?? ChromaticBounceTheme.maybeOf(context)?.mode ?? .contained,
        borderRadius: ArcaRadii.pill,
        baseColor: bg,
        borderWidth: 0.0,
        padding: const EdgeInsets.symmetric(
          horizontal: 10.0,
          vertical: ArcaSpacing.xxs,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: fg, size: 13.0),
          child: Row(
            mainAxisSize: .min,
            children: [
              if (leadingIcon != null) ...[
                leadingIcon!,
                const SizedBox(width: 5.0),
              ] else if (showDot) ...[
                ChromaticEmitter(
                  color: fg,
                  borderRadius: ArcaRadii.pill,
                  falloffRadius: 20.0,
                  intensity: 0.9,
                  enabled: variant != .neutral,
                  child: _StatusDot(color: fg, pulse: pulse),
                ),
                const SizedBox(width: 6.0),
              ],
              Text(
                label,
                style: ArcaTypography.labelSmall.copyWith(
                  color: fg,
                  fontWeight: .w600,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class const _StatusDot({
  required final Color color,
  required final bool pulse,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(color: color, borderRadius: ArcaRadii.pill);

    final coreDot = DecoratedBox(
      decoration: decoration,
      child: const SizedBox(width: 6.0, height: 6.0),
    );

    return switch (pulse) {
      false => coreDot,
      _ => SizedBox(
        width: 10.0,
        height: 10.0,
        child: Stack(
          alignment: .center,
          children: [
            RepeatingAnimationBuilder(
              animatable: Tween<double>(begin: 0.0, end: 1.0).chain(
                CurveTween(curve: Curves.easeOut),
              ),
              duration: ArcaDurations.pulsingAnimation,
              repeatMode: .restart,
              paused: !(ArcaUIControls.enableAnimations && ArcaUIControls.motionIntensity.pulseEnabled),
              builder: (context, value, child) {
                final scale = 0.7 + value * 1.1;
                final opacity = (1.0 - value) * 0.55;

                return Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: opacity,
                    child: DecoratedBox(
                      decoration: decoration,
                      child: const SizedBox(width: 8.0, height: 8.0),
                    ),
                  ),
                );
              },
            ),
            coreDot,
          ],
        ),
      ),
    };
  }
}
