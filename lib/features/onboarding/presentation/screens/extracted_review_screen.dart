import 'package:flutter/widgets.dart';

/// Baremetal overview screen displaying entered or extracted profile details.
final class const ExtractedReviewScreen({
  required final VoidCallback onConfirm,
  required final VoidCallback onEditManually,
  super.key,
  final VoidCallback? onBack,
  final String extractedName = '',
  final String extractedDob = '',
  final String extractedMedication = '',
  final String extractedAllergy = '',
  final String rawText = '',
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            if (onBack case final back?) _Tap(label: 'Back', semanticsLabel: 'Go back', onTap: back),
            const Text('Profile Overview'),
            const Text('100% On-Device'),
            const Text('Full Name'),
            Text(extractedName.isNotEmpty ? extractedName : '—'),
            const Text('Date of Birth'),
            Text(extractedDob.isNotEmpty ? extractedDob : '—'),
            const Text('Medication'),
            Text(extractedMedication.isNotEmpty ? extractedMedication : '—'),
            const Text('Known Allergy'),
            Text(extractedAllergy.isNotEmpty ? extractedAllergy : '—'),
            if (rawText.trim().isNotEmpty) ...[
              const Text('Recognized Text'),
              const Text('OCR'),
              Text(rawText.trim()),
            ],
            _Tap(
              label: 'Edit Details Manually',
              semanticsLabel: 'Edit profile fields manually',
              onTap: onEditManually,
            ),
            _Tap(
              label: 'Confirm & Create Vault',
              semanticsLabel: 'Confirm profile and create vault',
              onTap: onConfirm,
            ),
          ],
        ),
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
