import 'package:flutter/widgets.dart';

/// Baremetal screen for collecting the user name during manual onboarding.
final class const UserNameScreen({
  required final ValueChanged<String> onContinue,
  super.key,
  final String? initialName,
  final VoidCallback? onVoiceInput,
  final VoidCallback? onBack,
}) extends StatefulWidget {
  @override
  State<UserNameScreen> createState() => _UserNameScreenState();
}

final class _UserNameScreenState extends State<UserNameScreen> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void didUpdateWidget(UserNameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialName != oldWidget.initialName && widget.initialName != null && _controller.text.isEmpty) {
      _controller.text = widget.initialName!;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleVoiceDictation() {
    if (widget.onVoiceInput case final voice?) {
      voice();
    } else {
      setState(() => _controller.text = 'Alex Morgan');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          if (widget.onBack case final back?) _Tap(label: 'Back', semanticsLabel: 'Go back', onTap: back),
          const Text('Personal Identity'),
          Row(
            children: [
              Expanded(
                child: EditableText(
                  controller: _controller,
                  focusNode: _focusNode,
                  style: const TextStyle(),
                  cursorColor: const Color(0xFFFFFFFF),
                  backgroundCursorColor: const Color(0xFF000000),
                ),
              ),
              _Tap(
                label: 'Dictate',
                semanticsLabel: 'Dictate name with voice',
                onTap: _handleVoiceDictation,
              ),
            ],
          ),
          _Tap(
            label: 'Continue to Overview',
            semanticsLabel: 'Continue to profile overview',
            onTap: () {
              final text = _controller.text.trim();
              widget.onContinue(text.isNotEmpty ? text : 'Alex');
            },
          ),
        ],
      ),
    );
  }
}

final class const _Tap({
  required final String label,
  required final String semanticsLabel,
  final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: semanticsLabel,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: .opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(child: Text(label)),
      ),
    ),
  );
}
