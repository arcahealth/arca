import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Precision clinical progress meter for Arca.
///
/// Smoothly animates determinate [value] changes (`0.0..1.0`) along with its
/// tabular percentage readout, supports discrete stepped [segments], and
/// renders an indeterminate scanning sweep when [value] is `null`.
class const ArcaProgressBar({
  super.key,
  final double? value,
  final double height = 8.0,
  final int? segments,
  final Color? backgroundColor,
  final Color? progressColor,
  final String? label,
  final bool showPercentage = false,
  final String? semanticsLabel,
}) extends StatefulWidget {
  @override
  State<ArcaProgressBar> createState() => _ArcaProgressBarState();
}

class _ArcaProgressBarState extends State<ArcaProgressBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    final initial = widget.value?.clamp(0.0, 1.0) ?? 0.0;
    _animation = AlwaysStoppedAnimation(initial);
  }

  @override
  void didUpdateWidget(ArcaProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextValue = widget.value?.clamp(0.0, 1.0);
    final prevValue = oldWidget.value?.clamp(0.0, 1.0);
    if (nextValue != null && nextValue != prevValue) {
      final duration = ArcaUIControls.resolveDuration(
        const Duration(milliseconds: 600),
        context,
      );
      if (duration == Duration.zero) {
        _controller.stop();
        _animation = AlwaysStoppedAnimation(nextValue);
      } else {
        _controller.duration = duration;
        final startValue = _animation.value;
        _animation = Tween<double>(begin: startValue, end: nextValue).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        );
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final trackColor = widget.backgroundColor ?? colors.surfaceSubtle;
    final fillColor = widget.progressColor ?? colors.primary;
    final isIndeterminate = widget.value == null;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final currentValue = isIndeterminate ? 0.0 : _animation.value;
        final percentage = isIndeterminate ? null : (currentValue * 100).round();

        final Widget track;
        if (isIndeterminate) {
          track = _IndeterminateTrack(
            height: widget.height,
            trackColor: trackColor,
            fillColor: fillColor,
            borderColor: colors.borderSubtle,
          );
        } else if (widget.segments != null && widget.segments! > 1) {
          track = _SegmentedTrack(
            value: currentValue,
            segments: widget.segments!,
            height: widget.height,
            trackColor: trackColor,
            fillColor: fillColor,
            borderColor: colors.borderSubtle,
          );
        } else {
          track = _AnimatedFillTrack(
            value: currentValue,
            height: widget.height,
            trackColor: trackColor,
            fillColor: fillColor,
            borderColor: colors.borderSubtle,
          );
        }

        return Semantics(
          label: widget.semanticsLabel ?? widget.label ?? 'Progress',
          value: percentage != null ? '$percentage%' : 'In progress',
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              if (widget.label != null || (widget.showPercentage && percentage != null)) ...[
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    if (widget.label != null)
                      Flexible(
                        child: Text(
                          widget.label!,
                          style: ArcaTypography.labelSmall.copyWith(
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    if (widget.showPercentage && percentage != null)
                      Text(
                        '$percentage%',
                        style: ArcaTypography.labelSmall.copyWith(
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: ArcaSpacing.xs),
              ],
              track,
            ],
          ),
        );
      },
    );
  }
}

class const _AnimatedFillTrack({
  required final double value,
  required final double height,
  required final Color trackColor,
  required final Color fillColor,
  required final Color borderColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tipColor = Color.lerp(fillColor, const Color(0xFFFFFFFF), 0.35)!;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: ArcaRadii.pill,
        border: Border.all(color: borderColor, width: 0.75),
      ),
      clipBehavior: .antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fillWidth = constraints.maxWidth * value.clamp(0.0, 1.0);
          return Stack(
            children: [
              if (fillWidth > 0)
                Positioned(
                  left: 0.0,
                  top: 0.0,
                  bottom: 0.0,
                  width: fillWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: ArcaRadii.pill,
                      gradient: LinearGradient(
                        colors: [fillColor, tipColor],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: fillColor.withValues(alpha: 0.35),
                          blurRadius: 6.0,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class const _SegmentedTrack({
  required final double value,
  required final int segments,
  required final double height,
  required final Color trackColor,
  required final Color fillColor,
  required final Color borderColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < segments; i++) ...[
          if (i > 0) const SizedBox(width: 5.0),
          Expanded(
            child: _AnimatedFillTrack(
              value: ((value * segments) - i).clamp(0.0, 1.0),
              height: height,
              trackColor: trackColor,
              fillColor: fillColor,
              borderColor: borderColor,
            ),
          ),
        ],
      ],
    );
  }
}

class const _IndeterminateTrack({
  required final double height,
  required final Color trackColor,
  required final Color fillColor,
  required final Color borderColor,
}) extends StatefulWidget {
  @override
  State<_IndeterminateTrack> createState() => _IndeterminateTrackState();
}

class _IndeterminateTrackState extends State<_IndeterminateTrack> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ArcaUIControls.animationsEnabled(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.trackColor,
        borderRadius: ArcaRadii.pill,
        border: Border.all(color: widget.borderColor, width: 0.75),
      ),
      clipBehavior: .antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            final barWidth = constraints.maxWidth * 0.36;
            final left = -barWidth + (constraints.maxWidth + barWidth) * t;
            return Stack(
              children: [
                Positioned(
                  left: left,
                  top: 0.0,
                  bottom: 0.0,
                  width: barWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: ArcaRadii.pill,
                      gradient: LinearGradient(
                        colors: [
                          widget.fillColor.withValues(alpha: 0.15),
                          widget.fillColor,
                          widget.fillColor.withValues(alpha: 0.15),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
