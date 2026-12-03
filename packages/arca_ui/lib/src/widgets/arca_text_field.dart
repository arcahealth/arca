import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Accessible, decoupled text input field for Arca.
///
/// Built strictly on Flutter's core [EditableText] and foundation primitives,
/// adapting to [ArcaTheme.of(context)] with soft-modern [ArcaRadii.md]
/// geometry, focus ring, and optional helper or error messaging.
class const ArcaTextField({
  required final TextEditingController controller,
  super.key,
  final String? label,
  final String? hintText,
  final String? helperText,
  final String? errorText,
  final FocusNode? focusNode,
  final ValueChanged<String>? onChanged,
  final ValueChanged<String>? onSubmitted,
  final TextInputType? keyboardType,
  final TextInputAction? textInputAction,
  final TextCapitalization textCapitalization = .none,
  final bool obscureText = false,
  final bool enabled = true,
  final String? semanticsLabel,
  final Widget? leading,
  final Widget? trailing,
}) extends StatefulWidget {
  @override
  State<ArcaTextField> createState() => _ArcaTextFieldState();
}

class _ArcaTextFieldState extends State<ArcaTextField> {
  late FocusNode _internalFocusNode;
  bool _isFocused = false;
  bool _isHovered = false;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode;

  @override
  void initState() {
    super.initState();
    _internalFocusNode = FocusNode();
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(ArcaTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode).removeListener(
        _handleFocusChanged,
      );
      _effectiveFocusNode.addListener(_handleFocusChanged);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _internalFocusNode.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() => _isFocused = _effectiveFocusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final effectiveSemantics = widget.semanticsLabel ?? widget.label ?? widget.hintText ?? 'Text Input';

    final borderColor = !widget.enabled
        ? colors.borderSubtle
        : hasError
        ? colors.danger
        : _isFocused
        ? colors.primary
        : _isHovered
        ? colors.border
        : colors.borderSubtle;

    final ringColor = hasError ? colors.danger.withValues(alpha: 0.16) : colors.primary.withValues(alpha: 0.16);

    final backgroundColor = widget.enabled ? colors.surface : colors.surfaceSubtle;

    final textStyle = ArcaTypography.bodyLarge.copyWith(
      color: widget.enabled ? colors.textPrimary : colors.textMuted,
    );

    final statusMessage = hasError ? widget.errorText : widget.helperText;

    return Semantics(
      textField: true,
      enabled: widget.enabled,
      label: effectiveSemantics,
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: ArcaTypography.labelSmall.copyWith(
                color: hasError ? colors.danger : colors.textSecondary,
              ),
            ),
            const SizedBox(height: ArcaSpacing.xs),
          ],
          MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTap: widget.enabled ? () => _effectiveFocusNode.requestFocus() : null,
              behavior: .opaque,
              child: AnimatedContainer(
                duration: ArcaUIControls.resolveDuration(
                  const Duration(milliseconds: 140),
                  context,
                ),
                curve: Curves.easeOut,
                constraints: const BoxConstraints(minHeight: 48.0),
                padding: const EdgeInsets.symmetric(
                  horizontal: ArcaSpacing.md,
                  vertical: ArcaSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: ArcaRadii.md,
                  border: Border.all(
                    color: borderColor,
                    width: _isFocused || hasError ? 1.5 : 1.0,
                  ),
                  boxShadow: _isFocused && widget.enabled
                      ? [
                          BoxShadow(
                            color: ringColor,
                            spreadRadius: 3.0,
                            blurRadius: 0.0,
                          ),
                        ]
                      : null,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: colors.textSecondary, size: 18.0),
                  child: Row(
                    children: [
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: ArcaSpacing.xs),
                      ],
                      Expanded(
                        child: Stack(
                          alignment: .centerLeft,
                          children: [
                            EditableText(
                              controller: widget.controller,
                              focusNode: _effectiveFocusNode,
                              readOnly: !widget.enabled,
                              style: textStyle,
                              cursorColor: hasError ? colors.danger : colors.primary,
                              backgroundCursorColor: colors.surfaceElevated,
                              keyboardType: widget.keyboardType,
                              textInputAction: widget.textInputAction,
                              textCapitalization: widget.textCapitalization,
                              obscureText: widget.obscureText,
                              onChanged: widget.onChanged,
                              onSubmitted: widget.onSubmitted,
                            ),
                            if (widget.hintText != null)
                              ValueListenableBuilder<TextEditingValue>(
                                valueListenable: widget.controller,
                                builder: (context, value, _) {
                                  if (value.text.isNotEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return IgnorePointer(
                                    child: Text(
                                      widget.hintText!,
                                      style: ArcaTypography.bodyLarge.copyWith(
                                        color: colors.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: .ellipsis,
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      if (widget.trailing != null) ...[
                        const SizedBox(width: ArcaSpacing.xs),
                        widget.trailing!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (statusMessage != null && statusMessage.isNotEmpty) ...[
            const SizedBox(height: ArcaSpacing.xxs),
            Text(
              statusMessage,
              style: ArcaTypography.caption.copyWith(
                color: hasError ? colors.danger : colors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
