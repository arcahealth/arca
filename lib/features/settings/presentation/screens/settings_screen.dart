import 'package:flutter/widgets.dart';

/// Minimal settings screen placeholder.
final class const SettingsScreen({
  super.key,
  final VoidCallback? onBack,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              if (onBack case final back?)
                Semantics(
                  button: true,
                  label: 'Go back',
                  onTap: back,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: back,
                    behavior: .opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                      child: const Center(child: Text('Back')),
                    ),
                  ),
                ),
              const Text('Settings'),
            ],
          ),
        ],
      ),
    );
  }
}
