import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Tactile, system-adaptive binary toggle switch for Arca.
///
/// Enforces a minimum 48x48 dp touch target, keyboard focus ring,
/// haptic feedback, and full toggle semantics.
class const ArcaSwitch({
  required final bool value,
  required final ValueChanged<bool>? onChanged,
  super.key,
  final String? semanticsLabel,
}) extends StatefulWidget {
  @override
  State<ArcaSwitch> createState() => _ArcaSwitchState();
}

class _ArcaSwitchState extends State<ArcaSwitch> {
  bool _isFocused = false;
  bool _isPressed = false;

  bool get _isEnabled => widget.onChanged != null;

  void _toggle() {
    if (!_isEnabled) return;
    ArcaUIControls.selectionHaptic();
    widget.onChanged?.call(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final trackColor = widget.value
        ? (_isEnabled ? colors.primary : colors.primary.withValues(alpha: 0.45))
        : (_isEnabled ? colors.surfaceSubtle : colors.surfaceSubtle.withValues(alpha: 0.6));
    final trackBorder = widget.value
        ? (_isEnabled ? colors.primary : colors.primary.withValues(alpha: 0.45))
        : colors.border;
    final thumbColor = widget.value ? colors.onPrimary : colors.surfaceElevated;

    return Semantics(
      toggled: widget.value,
      enabled: _isEnabled,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _isEnabled,
        mouseCursor: _isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) => setState(() => _isFocused = focused),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(.enter): ActivateIntent(),
          SingleActivator(.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _toggle(),
          ),
        },
        child: GestureDetector(
          onTap: _isEnabled ? _toggle : null,
          onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
          behavior: .opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: AnimatedContainer(
                duration: ArcaUIControls.resolveDuration(
                  const Duration(milliseconds: 180),
                  context,
                ),
                curve: Curves.easeOutCubic,
                width: 48.0,
                height: 28.0,
                padding: const EdgeInsets.all(3.0),
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: ArcaRadii.pill,
                  border: Border.all(
                    color: _isFocused ? colors.primary : trackBorder,
                    width: 1.0,
                  ),
                  boxShadow: _isFocused
                      ? [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.22),
                            spreadRadius: 3.0,
                            blurRadius: 0.0,
                          ),
                        ]
                      : null,
                ),
                child: AnimatedAlign(
                  duration: ArcaUIControls.resolveDuration(
                    const Duration(milliseconds: 180),
                    context,
                  ),
                  curve: Curves.easeOutCubic,
                  alignment: widget.value ? .centerRight : .centerLeft,
                  child: AnimatedContainer(
                    duration: ArcaUIControls.resolveDuration(
                      const Duration(milliseconds: 120),
                      context,
                    ),
                    width: _isPressed ? 24.0 : 20.0,
                    height: 20.0,
                    decoration: BoxDecoration(
                      color: thumbColor,
                      borderRadius: ArcaRadii.pill,
                      border: widget.value ? null : Border.all(color: colors.borderSubtle, width: 1.0),
                    ),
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
