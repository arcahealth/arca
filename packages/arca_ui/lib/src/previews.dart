import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

import 'preview_sizes.dart';
import 'tokens/tokens.dart';
import 'widgets/widgets.dart';

/// Shared dark-surface wrapper for Arca UI widget previews.
Widget arcaPreviewWrapper(Widget child) => Directionality(
  textDirection: .ltr,
  child: ArcaTheme(
    colors: ArcaColorScheme.dark,
    child: ColoredBox(
      color: ArcaColorScheme.dark.background,
      child: Padding(
        padding: const EdgeInsets.all(ArcaSpacing.md),
        child: child,
      ),
    ),
  ),
);

@Preview(name: 'Typography', group: 'Foundations', wrapper: arcaPreviewWrapper)
Widget previewArcaTypography() => Builder(
  builder: (context) {
    final colors = ArcaTheme.of(context);
    return SizedBox(
      width: 340,
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Text(
            'Health Vault',
            style: ArcaTypography.display.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: ArcaSpacing.xs),
          Text(
            'Recent Lab Results',
            style: ArcaTypography.headline.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: ArcaSpacing.xs),
          Text(
            'Comprehensive Metabolic Panel',
            style: ArcaTypography.title.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: ArcaSpacing.xs),
          Text(
            'Normal body text (15 px): All records are encrypted and stored locally on this device.',
            style: ArcaTypography.body.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: ArcaSpacing.xs),
          Text(
            'Secondary body (14 px): Fasting sample collected at 08:15 AM.',
            style: ArcaTypography.bodyMedium.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: ArcaSpacing.xs),
          Text(
            'Patient Name',
            style: ArcaTypography.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: ArcaSpacing.xxs),
          Text(
            'Last synced 2 minutes ago',
            style: ArcaTypography.caption.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: ArcaSpacing.sm),
          Text(
            '182.4 mg/dL',
            style: ArcaTypography.metricLarge.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  },
);

@Preview(name: 'Color Schemes', group: 'Foundations')
Widget previewArcaColorSchemes() => Directionality(
  textDirection: .ltr,
  child: Row(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      _ColorSchemeCard(title: 'Light', scheme: ArcaColorScheme.light),
      const SizedBox(width: ArcaSpacing.md),
      _ColorSchemeCard(title: 'Dark', scheme: ArcaColorScheme.dark),
    ],
  ),
);

@Preview(name: 'Radii', group: 'Foundations', wrapper: arcaPreviewWrapper)
Widget previewArcaRadii() => Row(
  mainAxisSize: .min,
  children: [
    _RadiusSample(label: 'sm 8', radius: ArcaRadii.sm),
    const SizedBox(width: ArcaSpacing.sm),
    _RadiusSample(label: 'md 12', radius: ArcaRadii.md),
    const SizedBox(width: ArcaSpacing.sm),
    _RadiusSample(label: 'lg 16', radius: ArcaRadii.lg),
    const SizedBox(width: ArcaSpacing.sm),
    _RadiusSample(label: 'pill', radius: ArcaRadii.pill),
  ],
);

@Preview(name: 'Badges', group: 'Indicators', wrapper: arcaPreviewWrapper)
Widget previewArcaBadges() => const Wrap(
  spacing: ArcaSpacing.xs,
  runSpacing: ArcaSpacing.xs,
  children: [
    ArcaBadge(label: 'NORMAL', variant: .normal),
    ArcaBadge(label: 'WARNING', variant: .warning),
    ArcaBadge(label: 'CRITICAL', variant: .critical),
    ArcaBadge(label: 'INFO', variant: .info),
    ArcaBadge(label: 'NEUTRAL', variant: .neutral),
  ],
);

@Preview(name: 'Buttons', group: 'Actions', wrapper: arcaPreviewWrapper)
Widget previewArcaButtons() => SizedBox(
  width: 280,
  child: Column(
    mainAxisSize: .min,
    crossAxisAlignment: .stretch,
    children: [
      ArcaButton(label: 'Primary Action', onPressed: () {}),
      const SizedBox(height: ArcaSpacing.sm),
      ArcaButton(label: 'Secondary Action', variant: .secondary, onPressed: () {}),
      const SizedBox(height: ArcaSpacing.sm),
      ArcaButton(label: 'Ghost Action', variant: .ghost, onPressed: () {}),
      const SizedBox(height: ArcaSpacing.sm),
      const ArcaButton(label: 'Disabled Action', onPressed: null),
    ],
  ),
);

@Preview(name: 'Card', group: 'Surfaces', wrapper: arcaPreviewWrapper)
Widget previewArcaCard() => SizedBox(
  width: 320,
  child: ArcaCard(
    onTap: () {},
    child: Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        const Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Text('LIPID PANEL', style: ArcaTypography.label),
            ArcaBadge(label: 'NORMAL', variant: .normal),
          ],
        ),
        const SizedBox(height: ArcaSpacing.xs),
        Text('Cholesterol Total: 182 mg/dL', style: ArcaTypography.bodyMedium),
      ],
    ),
  ),
);

@Preview(name: 'Divider', group: 'Surfaces', wrapper: arcaPreviewWrapper)
Widget previewArcaDivider() => const SizedBox(
  width: 280,
  child: Column(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      Text('SECTION A', style: ArcaTypography.label),
      ArcaDivider(),
      Text('SECTION B', style: ArcaTypography.label),
    ],
  ),
);

@Preview(
  name: 'Header',
  group: 'Layout',
  size: PreviewSizes.bar,
  wrapper: arcaPreviewWrapper,
)
Widget previewArcaHeader() => ArcaHeader(
  title: 'Medical Vault',
  subtitle: 'On-device encrypted records',
  trailing: ArcaButton(label: 'Add', variant: .secondary, onPressed: () {}),
);

@Preview(name: 'Progress Bar', group: 'Indicators', wrapper: arcaPreviewWrapper)
Widget previewArcaProgressBar() => const SizedBox(
  width: 280,
  child: Column(
    mainAxisSize: .min,
    children: [
      ArcaProgressBar(value: 0.25),
      SizedBox(height: ArcaSpacing.md),
      ArcaProgressBar(value: 0.65),
      SizedBox(height: ArcaSpacing.md),
      ArcaProgressBar(value: 1.0, progressColor: ArcaColors.success),
    ],
  ),
);

@Preview(name: 'Text Field', group: 'Inputs', wrapper: arcaPreviewWrapper)
Widget previewArcaTextField() => const SizedBox(
  width: 320,
  child: _PreviewTextField(),
);

@Preview(
  name: 'Bottom Bar',
  group: 'Layout',
  size: PreviewSizes.bar,
  wrapper: arcaPreviewWrapper,
)
Widget previewArcaBottomBar() => ArcaBottomBar(
  leading: ArcaButton(label: 'Back', variant: .secondary, onPressed: () {}),
  trailing: ArcaButton(label: 'Continue', onPressed: () {}),
);

@Preview(
  name: 'Scaffold',
  group: 'Layout',
  size: PreviewSizes.scaffold,
)
Widget previewArcaScaffold() => Directionality(
  textDirection: .ltr,
  child: ArcaScaffold(
    header: const ArcaHeader(
      title: 'Arca Design System',
      subtitle: 'Swiss typographic minimalism',
    ),
    body: Padding(
      padding: const EdgeInsets.all(ArcaSpacing.lg),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const ArcaProgressBar(value: 0.5),
          const SizedBox(height: ArcaSpacing.lg),
          ArcaCard(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text('VITALS SUMMARY', style: ArcaTypography.label),
                const SizedBox(height: ArcaSpacing.xs),
                Text('All records stored locally.', style: ArcaTypography.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    ),
    bottomBar: ArcaBottomBar(
      leading: ArcaButton(label: 'Cancel', variant: .secondary, onPressed: () {}),
      trailing: ArcaButton(label: 'Save', onPressed: () {}),
    ),
  ),
);

class _PreviewTextField extends StatefulWidget {
  const _PreviewTextField();

  @override
  State<_PreviewTextField> createState() => _PreviewTextFieldState();
}

class _PreviewTextFieldState extends State<_PreviewTextField> {
  final _controller = TextEditingController(text: 'Avery');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ArcaTextField(
      controller: _controller,
      label: 'PATIENT NAME',
      hintText: 'Enter full name',
    );
  }
}

class _ColorSchemeCard extends StatelessWidget {
  const _ColorSchemeCard({required this.title, required this.scheme});

  final String title;
  final ArcaColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final swatches = [
      ('Background', scheme.background),
      ('Surface', scheme.surface),
      ('Subtle', scheme.surfaceSubtle),
      ('Primary', scheme.primary),
      ('Success', scheme.success),
      ('Warning', scheme.warning),
      ('Danger', scheme.danger),
    ];

    return Container(
      width: 200,
      padding: const EdgeInsets.all(ArcaSpacing.md),
      decoration: BoxDecoration(
        color: scheme.background,
        borderRadius: ArcaRadii.md,
        border: Border.all(color: scheme.borderSubtle),
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text(
            title,
            style: ArcaTypography.title.copyWith(color: scheme.textPrimary),
          ),
          const SizedBox(height: ArcaSpacing.sm),
          for (final (name, color) in swatches) ...[
            Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: ArcaRadii.xs,
                    border: Border.all(color: scheme.borderSubtle),
                  ),
                ),
                const SizedBox(width: ArcaSpacing.xs),
                Expanded(
                  child: Text(
                    name,
                    style: ArcaTypography.caption.copyWith(color: scheme.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ArcaSpacing.xxs),
          ],
        ],
      ),
    );
  }
}

class _RadiusSample extends StatelessWidget {
  const _RadiusSample({required this.label, required this.radius});

  final String label;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    return Container(
      width: 64,
      height: 44,
      alignment: .center,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: radius,
        border: Border.all(color: colors.border),
      ),
      child: Text(label, style: ArcaTypography.caption),
    );
  }
}
