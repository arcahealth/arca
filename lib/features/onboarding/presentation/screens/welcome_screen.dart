import 'package:flutter/widgets.dart';

/// Baremetal first-launch welcome screen.
final class const WelcomeScreen({
  super.key,
  final VoidCallback? onStart,
  final VoidCallback? onSkip,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const Text('ARCA'),
          const Text('Your medical records.\nEncrypted on your device.'),
          const Spacer(),
          _Tap(
            label: 'Get Started',
            semanticsLabel: 'Get started with Arca onboarding',
            onTap: onStart,
          ),
          if (onSkip case final skip?)
            _Tap(
              label: 'Skip Setup',
              semanticsLabel: 'Skip onboarding setup and enter Arca',
              onTap: skip,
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
