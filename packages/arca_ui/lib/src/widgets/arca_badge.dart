import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

enum ArcaBadgeVariant { normal, warning, critical, info, neutral }

/// Clinical status pill badge with live animated status indicator.
class const ArcaBadge({
  required final String label,
  super.key,
  final ArcaBadgeVariant variant = .neutral,
  final bool showDot = true,
  final bool pulse = false,
  final Widget? leadingIcon,
  final String? semanticsLabel,
}) extends StatelessWidget {
  (Color bg, Color fg, Color border) _resolveColors(ArcaColorScheme colors) {
    final borderAlpha = colors.brightness == .dark ? 0.28 : 0.18;
    return switch (variant) {
      .normal => (
        colors.successSubtle,
        colors.success,
        colors.success.withValues(alpha: borderAlpha),
      ),
      .warning => (
        colors.warningSubtle,
        colors.warning,
        colors.warning.withValues(alpha: borderAlpha),
      ),
      .critical => (
        colors.dangerSubtle,
        colors.danger,
        colors.danger.withValues(alpha: borderAlpha),
      ),
      .info => (
        colors.infoSubtle,
        colors.info,
        colors.info.withValues(alpha: borderAlpha),
      ),
      .neutral => (
        colors.surfaceSubtle,
        colors.textSecondary,
        colors.borderSubtle,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final (bg, fg, border) = _resolveColors(colors);

    return Semantics(
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: ArcaRadii.pill,
          border: Border.all(color: border, width: 1.0),
        ),
        child: Padding(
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
                  _StatusDot(color: fg, pulse: pulse),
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
      ),
    );
  }
}

class const _StatusDot({
  required final Color color,
  required final bool pulse,
}) extends StatefulWidget {
  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot> with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  void _syncPulse() {
    final shouldPulse = widget.pulse && ArcaUIControls.resolveMotionIntensity(context) == .full;
    if (shouldPulse && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat();
    } else if (!shouldPulse && _controller != null) {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(_StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coreDot = DecoratedBox(
      decoration: BoxDecoration(color: widget.color, borderRadius: ArcaRadii.pill),
      child: const SizedBox(width: 6.0, height: 6.0),
    );

    final controller = _controller;
    if (controller == null) return coreDot;

    return SizedBox(
      width: 10.0,
      height: 10.0,
      child: Stack(
        alignment: .center,
        children: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final t = Curves.easeOut.transform(controller.value);
              return Transform.scale(
                scale: 0.7 + t * 1.1,
                child: Opacity(
                  opacity: (1.0 - t) * 0.55,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: ArcaRadii.pill,
                    ),
                    child: const SizedBox(width: 8.0, height: 8.0),
                  ),
                ),
              );
            },
          ),
          coreDot,
        ],
      ),
    );
  }
}
