import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Option descriptor for [ArcaSegmentedControl].
class const ArcaSegment<T>({
  required final T value,
  required final String label,
  final Widget? icon,
  final String? semanticsLabel,
});

/// Tactile segmented control with smooth sliding thumb and drag-to-select.
class const ArcaSegmentedControl<T>({
  required final List<ArcaSegment<T>> segments,
  required final T selectedValue,
  required final ValueChanged<T> onChanged,
  super.key,
}) extends StatefulWidget {
  @override
  State<ArcaSegmentedControl<T>> createState() => _ArcaSegmentedControlState<T>();
}

class _ArcaSegmentedControlState<T> extends State<ArcaSegmentedControl<T>> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );
  late Animation<double> _thumbPosition;
  double _currentPosition = 0.0;
  bool _isDragging = false;

  int get _activeIndex {
    final idx = widget.segments.indexWhere(
      (s) => s.value == widget.selectedValue,
    );
    return idx < 0 ? 0 : idx;
  }

  @override
  void initState() {
    super.initState();
    _currentPosition = _activeIndex.toDouble();
    _thumbPosition = AlwaysStoppedAnimation(_currentPosition);
    _controller.addListener(() {
      setState(() => _currentPosition = _thumbPosition.value);
    });
  }

  @override
  void didUpdateWidget(ArcaSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging &&
        (oldWidget.selectedValue != widget.selectedValue || oldWidget.segments.length != widget.segments.length)) {
      _animateTo(_activeIndex.toDouble());
    }
  }

  void _animateTo(double target) {
    final duration = ArcaUIControls.resolveDuration(
      const Duration(milliseconds: 240),
      context,
    );
    if (duration == Duration.zero) {
      _controller.stop();
      setState(() {
        _currentPosition = target;
        _thumbPosition = AlwaysStoppedAnimation(target);
      });
      return;
    }
    _controller.duration = duration;
    _thumbPosition = Tween<double>(begin: _currentPosition, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward(from: 0.0);
  }

  void _handleDragStart(DragStartDetails details) {
    _controller.stop();
    setState(() => _isDragging = true);
  }

  void _handleDragUpdate(DragUpdateDetails details, double segmentWidth) {
    if (segmentWidth <= 0 || widget.segments.isEmpty) return;
    final maxIndex = (widget.segments.length - 1).toDouble();
    final nextPos = (_currentPosition + details.delta.dx / segmentWidth).clamp(
      0.0,
      maxIndex,
    );
    setState(() => _currentPosition = nextPos);

    final hoveredIndex = nextPos.round().clamp(0, widget.segments.length - 1);
    final hoveredValue = widget.segments[hoveredIndex].value;
    if (hoveredValue != widget.selectedValue) {
      ArcaUIControls.selectionHaptic();
      widget.onChanged(hoveredValue);
    }
  }

  void _handleDragEnd([DragEndDetails? _]) {
    setState(() => _isDragging = false);
    _animateTo(_activeIndex.toDouble());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.segments.isEmpty) return const SizedBox.shrink();

    final colors = ArcaTheme.of(context);
    final isDark = colors.brightness == .dark;
    final trackColor = isDark ? colors.surface : colors.surfaceSubtle;
    final thumbColor = isDark ? Color.lerp(colors.surfaceElevated, colors.textPrimary, 0.08)! : colors.surfaceElevated;
    final thumbBorder = isDark ? colors.border : colors.borderSubtle;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: ArcaRadii.md,
        border: Border.all(color: colors.borderSubtle, width: 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segmentWidth = constraints.maxWidth / widget.segments.length;
            final thumbLeft = _currentPosition * segmentWidth;

            return GestureDetector(
              onHorizontalDragStart: _handleDragStart,
              onHorizontalDragUpdate: (d) => _handleDragUpdate(d, segmentWidth),
              onHorizontalDragEnd: _handleDragEnd,
              onHorizontalDragCancel: _handleDragEnd,
              behavior: .opaque,
              child: SizedBox(
                height: 44.0,
                child: Stack(
                  children: [
                    Positioned(
                      left: thumbLeft,
                      top: 0.0,
                      bottom: 0.0,
                      width: segmentWidth,
                      child: AnimatedScale(
                        duration: ArcaUIControls.resolveDuration(
                          const Duration(milliseconds: 120),
                          context,
                        ),
                        curve: Curves.easeOutCubic,
                        scale: _isDragging ? ArcaUIControls.resolveScale(0.97, context) : 1.0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: thumbColor,
                            borderRadius: ArcaRadii.sm,
                            border: Border.all(
                              color: thumbBorder,
                              width: 1.0,
                            ),
                            boxShadow: !isDark
                                ? const [
                                    BoxShadow(
                                      color: Color(0x141C1917),
                                      blurRadius: 5.0,
                                      offset: Offset(0.0, 1.5),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.segments.length; i++)
                          Expanded(
                            child: _SegmentButton(
                              segment: widget.segments[i],
                              isSelected: widget.segments[i].value == widget.selectedValue,
                              onTap: () {
                                if (widget.segments[i].value != widget.selectedValue) {
                                  ArcaUIControls.selectionHaptic();
                                  widget.onChanged(widget.segments[i].value);
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class const _SegmentButton<T>({
  required final ArcaSegment<T> segment,
  required final bool isSelected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fgColor = isSelected ? colors.textPrimary : colors.textMuted;

    return Semantics(
      button: true,
      selected: isSelected,
      label: segment.semanticsLabel ?? segment.label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: .opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48.0, minHeight: 44.0),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ArcaSpacing.xs),
              child: IconTheme.merge(
                data: IconThemeData(color: fgColor, size: 16.0),
                child: Row(
                  mainAxisSize: .min,
                  mainAxisAlignment: .center,
                  children: [
                    if (segment.icon != null) ...[
                      segment.icon!,
                      const SizedBox(width: 6.0),
                    ],
                    Flexible(
                      child: AnimatedDefaultTextStyle(
                        duration: ArcaUIControls.resolveDuration(
                          const Duration(milliseconds: 180),
                          context,
                        ),
                        style: ArcaTypography.label.copyWith(
                          color: fgColor,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                        child: Text(
                          segment.label,
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
