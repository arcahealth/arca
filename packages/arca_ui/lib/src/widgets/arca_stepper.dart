import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Tactile numeric stepper for clinical quantities, dosages, and counts.
///
/// Provides minimum 48x48 dp increment/decrement targets, haptic feedback,
/// and a directional rolling tabular numeric readout.
class const ArcaStepper({
  required final int value,
  required final ValueChanged<int>? onChanged,
  super.key,
  final int min = 0,
  final int max = 999,
  final int step = 1,
  final String? unit,
  final String? semanticsLabel,
}) extends StatefulWidget {
  @override
  State<ArcaStepper> createState() => _ArcaStepperState();
}

class _ArcaStepperState extends State<ArcaStepper> {
  int _direction = 1; // +1 = up/increment, -1 = down/decrement

  @override
  void didUpdateWidget(ArcaStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _direction = widget.value > oldWidget.value ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final canDecrement = widget.onChanged != null && widget.value - widget.step >= widget.min;
    final canIncrement = widget.onChanged != null && widget.value + widget.step <= widget.max;

    return Semantics(
      label: widget.semanticsLabel ?? 'Value',
      value: widget.unit != null ? '${widget.value} ${widget.unit}' : '${widget.value}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: ArcaRadii.md,
          border: Border.all(color: colors.borderSubtle, width: 1.0),
        ),
        child: Row(
          mainAxisSize: .min,
          children: [
            _StepperAction(
              isIncrement: false,
              enabled: canDecrement,
              semanticsLabel: 'Decrease ${widget.semanticsLabel ?? 'value'}',
              onTap: () {
                ArcaUIControls.selectionHaptic();
                widget.onChanged?.call(
                  (widget.value - widget.step).clamp(widget.min, widget.max),
                );
              },
            ),
            Container(
              width: 1.0,
              height: 24.0,
              color: colors.borderSubtle,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 76.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ArcaSpacing.sm),
                child: Row(
                  mainAxisSize: .min,
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .baseline,
                  textBaseline: .alphabetic,
                  children: [
                    ClipRect(
                      child: AnimatedSwitcher(
                        duration: ArcaUIControls.resolveDuration(
                          const Duration(milliseconds: 240),
                          context,
                        ),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final isIncoming = child.key == ValueKey(widget.value);
                          final beginOffset = isIncoming
                              ? Offset(0.0, 0.7 * _direction)
                              : Offset(0.0, -0.7 * _direction);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: beginOffset,
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          '${widget.value}',
                          key: ValueKey(widget.value),
                          style: ArcaTypography.metricMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    if (widget.unit != null) ...[
                      const SizedBox(width: 4.0),
                      Text(
                        widget.unit!,
                        style: ArcaTypography.caption.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              width: 1.0,
              height: 24.0,
              color: colors.borderSubtle,
            ),
            _StepperAction(
              isIncrement: true,
              enabled: canIncrement,
              semanticsLabel: 'Increase ${widget.semanticsLabel ?? 'value'}',
              onTap: () {
                ArcaUIControls.selectionHaptic();
                widget.onChanged?.call(
                  (widget.value + widget.step).clamp(widget.min, widget.max),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class const _StepperAction({
  required final bool isIncrement,
  required final bool enabled,
  required final String semanticsLabel,
  required final VoidCallback onTap,
}) extends StatefulWidget {
  @override
  State<_StepperAction> createState() => _StepperActionState();
}

class _StepperActionState extends State<_StepperAction> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fgColor = widget.enabled ? colors.textPrimary : colors.textMuted;

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticsLabel,
      onTap: widget.enabled ? widget.onTap : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: widget.enabled,
        onShowHoverHighlight: (hovered) => setState(() => _isHovered = hovered),
        child: GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          onTapDown: widget.enabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: widget.enabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: () => setState(() => _isPressed = false),
          behavior: .opaque,
          child: AnimatedScale(
            duration: ArcaUIControls.resolveDuration(
              const Duration(milliseconds: 90),
              context,
            ),
            scale: widget.enabled && _isPressed ? ArcaUIControls.resolveScale(0.90, context) : 1.0,
            child: AnimatedContainer(
              duration: ArcaUIControls.resolveDuration(
                const Duration(milliseconds: 100),
                context,
              ),
              width: 48.0,
              height: 48.0,
              decoration: BoxDecoration(
                color: widget.enabled && (_isPressed || _isHovered) ? colors.surfaceSubtle : const Color(0x00000000),
                borderRadius: ArcaRadii.sm,
              ),
              child: Center(
                child: CustomPaint(
                  size: const Size.square(14.0),
                  painter: _PlusMinusPainter(
                    isPlus: widget.isIncrement,
                    color: fgColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlusMinusPainter extends CustomPainter {
  const _PlusMinusPainter({required this.isPlus, required this.color});

  final bool isPlus;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = .stroke
      ..strokeWidth = 2.0
      ..strokeCap = .round;

    final midY = size.height / 2;
    canvas.drawLine(Offset(1.0, midY), Offset(size.width - 1.0, midY), paint);
    if (isPlus) {
      final midX = size.width / 2;
      canvas.drawLine(Offset(midX, 1.0), Offset(midX, size.height - 1.0), paint);
    }
  }

  @override
  bool shouldRepaint(_PlusMinusPainter oldDelegate) => oldDelegate.isPlus != isPlus || oldDelegate.color != color;
}
