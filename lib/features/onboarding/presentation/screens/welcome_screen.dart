import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:arca_ui/arca_ui.dart';
import 'package:arca/core/widgets/widgets.dart';

/// Minimal first-launch welcome screen greeting the user.
///
/// Follows Swiss typographic minimalism: stark left-aligned hierarchy,
/// crisp architectural divider rules, and clean, clinical copy.
/// Provides direct entry points to profile setup or skipping onboarding.
class const WelcomeScreen({
  super.key,
  final VoidCallback? onStart,
  final VoidCallback? onScanDocument,
  final VoidCallback? onSkip,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ArcaScaffold(
      bottomBar: ArcaBottomBar(
        showTopDivider: false,
        padding: const EdgeInsets.symmetric(
          horizontal: ArcaSpacing.lg,
          vertical: ArcaSpacing.md,
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            ArcaButton(
              label: 'Get Started',
              trailingIcon: const PhosphorIcon(
                PhosphorIconsBold.arrowRight,
                size: 18,
              ),
              variant: .primary,
              semanticsLabel: 'Get started with Arca onboarding',
              onPressed: onStart,
            ),
            NullableBuilder(
              onScanDocument,
              builder: (context, scanDocument) => Padding(
                padding: const EdgeInsets.only(top: ArcaSpacing.xs),
                child: ArcaButton(
                  label: 'Scan Medical Record',
                  leadingIcon: const PhosphorIcon(
                    PhosphorIconsBold.scan,
                    size: 18,
                  ),
                  variant: .secondary,
                  semanticsLabel: 'Scan medical record for onboarding',
                  onPressed: scanDocument,
                ),
              ),
            ),
            NullableBuilder(
              onSkip,
              builder: (context, skip) => Padding(
                padding: const EdgeInsets.only(top: ArcaSpacing.xs),
                child: ArcaButton(
                  label: 'Skip Setup',
                  variant: .ghost,
                  semanticsLabel: 'Skip onboarding setup and enter Arca',
                  onPressed: skip,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ArcaSpacing.lg,
            vertical: ArcaSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text(
                    'ARCA',
                    style: ArcaTypography.label.copyWith(
                      color: ArcaColors.textPrimary,
                    ),
                  ),
                  Text(
                    'HEALTH VAULT',
                    style: ArcaTypography.label.copyWith(
                      color: ArcaColors.textMuted,
                    ),
                  ),
                ],
              ),
              const ArcaDivider(
                margin: EdgeInsets.symmetric(vertical: ArcaSpacing.md),
              ),
              const Spacer(),
              const Text(
                'Your medical records.\nEncrypted on your device.',
                style: ArcaTypography.display,
              ),
              const SizedBox(height: ArcaSpacing.md),
              Text(
                'A private health vault for your clinical records, prescriptions, and vitals. Everything is processed and stored on-device with zero cloud dependencies.',
                style: ArcaTypography.bodyLarge.copyWith(
                  color: ArcaColors.textSecondary,
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Welcome Screen',
  group: 'Onboarding',
  size: PreviewSizes.phone,
)
Widget previewWelcomeScreen() => Directionality(
  textDirection: .ltr,
  child: WelcomeScreen(
    onStart: () {},
    onScanDocument: () {},
    onSkip: () {},
  ),
);
