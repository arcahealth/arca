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

@Preview(name: 'Badges', group: 'Indicators')
Widget previewArcaBadges() => const Directionality(
  textDirection: .ltr,
  child: Row(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      _LightDarkBadgeShowcase(title: 'Light', scheme: ArcaColorScheme.light),
      SizedBox(width: ArcaSpacing.md),
      _LightDarkBadgeShowcase(title: 'Dark', scheme: ArcaColorScheme.dark),
    ],
  ),
);

@Preview(name: 'Buttons', group: 'Actions')
Widget previewArcaButtons() => const Directionality(
  textDirection: .ltr,
  child: Row(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      _LightDarkButtonShowcase(title: 'Light', scheme: ArcaColorScheme.light),
      SizedBox(width: ArcaSpacing.md),
      _LightDarkButtonShowcase(title: 'Dark', scheme: ArcaColorScheme.dark),
    ],
  ),
);

@Preview(name: 'Segmented & Stepper', group: 'Actions')
Widget previewArcaSegmentedAndStepper() => const Directionality(
  textDirection: .ltr,
  child: Row(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      _LightDarkControlsShowcase(title: 'Light', scheme: ArcaColorScheme.light),
      SizedBox(width: ArcaSpacing.md),
      _LightDarkControlsShowcase(title: 'Dark', scheme: ArcaColorScheme.dark),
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

@Preview(name: 'Progress Bar', group: 'Indicators')
Widget previewArcaProgressBar() => const Directionality(
  textDirection: .ltr,
  child: Row(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      _LightDarkProgressShowcase(title: 'Light', scheme: ArcaColorScheme.light),
      SizedBox(width: ArcaSpacing.md),
      _LightDarkProgressShowcase(title: 'Dark', scheme: ArcaColorScheme.dark),
    ],
  ),
);

@Preview(name: 'Text Field', group: 'Inputs', wrapper: arcaPreviewWrapper)
Widget previewArcaTextField() => const SizedBox(
  width: 320,
  child: _PreviewTextField(),
);

@Preview(name: 'Switch', group: 'Controls', wrapper: arcaPreviewWrapper)
Widget previewArcaSwitch() => const SizedBox(
  width: 320,
  child: _PreviewSwitch(),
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
      subtitle: 'Adaptive soft-modern clinical UI',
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

@Preview(
  name: 'Navigation Bar',
  group: 'Layout',
  size: PreviewSizes.bar,
  wrapper: arcaPreviewWrapper,
)
Widget previewArcaNavigationBar() => ArcaNavigationBar(
  selectedIndex: 0,
  onSelected: (_) {},
  items: const [
    ArcaNavigationItem(label: 'Vault', icon: _PreviewGlyph('V')),
    ArcaNavigationItem(label: 'Records', icon: _PreviewGlyph('R'), showBadge: true),
    ArcaNavigationItem(label: 'Settings', icon: _PreviewGlyph('S')),
  ],
);

@Preview(
  name: 'Scrollable Scaffold',
  group: 'Layout',
  size: PreviewSizes.scaffold,
)
Widget previewArcaScrollableScaffold() => Directionality(
  textDirection: .ltr,
  child: ArcaScaffold(
    slivers: [
      ArcaSliverHeader(
        title: 'Health Vault',
        subtitle: 'Encrypted on-device clinical records',
        trailing: ArcaButton(
          label: 'Add',
          variant: .secondary,
          onPressed: () {},
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(ArcaSpacing.md),
        sliver: SliverList.separated(
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: ArcaSpacing.sm),
          itemBuilder: (context, index) => ArcaCard(
            child: Text(
              'Clinical Record #${index + 1}',
              style: ArcaTypography.body,
            ),
          ),
        ),
      ),
    ],
    navigationBar: ArcaNavigationBar(
      selectedIndex: 0,
      onSelected: (_) {},
      items: const [
        ArcaNavigationItem(label: 'Vault', icon: _PreviewGlyph('V')),
        ArcaNavigationItem(label: 'Records', icon: _PreviewGlyph('R')),
        ArcaNavigationItem(label: 'Settings', icon: _PreviewGlyph('S')),
      ],
    ),
  ),
);

class const _PreviewGlyph(final String glyph) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    return SizedBox.square(
      dimension: iconTheme.size ?? 20.0,
      child: Center(
        child: Text(
          glyph,
          style: ArcaTypography.label.copyWith(
            color: iconTheme.color,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

class _PreviewTextField extends StatefulWidget {
  const _PreviewTextField();

  @override
  State<_PreviewTextField> createState() => _PreviewTextFieldState();
}

class _PreviewTextFieldState extends State<_PreviewTextField> {
  final _controller = TextEditingController(text: 'Avery');
  final _errorController = TextEditingController(text: 'Invalid');

  @override
  void dispose() {
    _controller.dispose();
    _errorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        ArcaTextField(
          controller: _controller,
          label: 'PATIENT NAME',
          hintText: 'Enter full name',
          helperText: 'Stored encrypted on-device',
        ),
        const SizedBox(height: ArcaSpacing.md),
        ArcaTextField(
          controller: _errorController,
          label: 'DATE OF BIRTH',
          errorText: 'Use YYYY-MM-DD format',
        ),
      ],
    );
  }
}

class _PreviewSwitch extends StatefulWidget {
  const _PreviewSwitch();

  @override
  State<_PreviewSwitch> createState() => _PreviewSwitchState();
}

class _PreviewSwitchState extends State<_PreviewSwitch> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return ArcaCard(
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text('Biometric Lock', style: ArcaTypography.titleMedium),
                SizedBox(height: ArcaSpacing.xxs),
                Text(
                  'Require Face ID to open vault',
                  style: ArcaTypography.bodyMedium,
                ),
              ],
            ),
          ),
          ArcaSwitch(
            value: _enabled,
            semanticsLabel: 'Biometric Lock',
            onChanged: (v) => setState(() => _enabled = v),
          ),
        ],
      ),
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

class const _LightDarkBadgeShowcase({
  required final String title,
  required final ArcaColorScheme scheme,
}) extends StatefulWidget {
  @override
  State<_LightDarkBadgeShowcase> createState() => _LightDarkBadgeShowcaseState();
}

class _LightDarkBadgeShowcaseState extends State<_LightDarkBadgeShowcase> {
  @override
  Widget build(BuildContext context) {
    return ArcaTheme(
      colors: widget.scheme,
      child: Container(
        width: 270,
        padding: const EdgeInsets.all(ArcaSpacing.md),
        decoration: BoxDecoration(
          color: widget.scheme.background,
          borderRadius: ArcaRadii.md,
          border: Border.all(color: widget.scheme.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Text(
              widget.title,
              style: ArcaTypography.label.copyWith(
                color: widget.scheme.textMuted,
              ),
            ),
            const SizedBox(height: ArcaSpacing.sm),
            const Wrap(
              spacing: ArcaSpacing.xs,
              runSpacing: ArcaSpacing.xs,
              children: [
                ArcaBadge(label: 'Normal', variant: .normal),
                ArcaBadge(label: 'Borderline', variant: .warning),
                ArcaBadge(label: 'Critical', variant: .critical),
                ArcaBadge(label: 'On-Device', variant: .info),
                ArcaBadge(label: 'Archived', variant: .neutral),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _LightDarkButtonShowcase({
  required final String title,
  required final ArcaColorScheme scheme,
}) extends StatefulWidget {
  @override
  State<_LightDarkButtonShowcase> createState() => _LightDarkButtonShowcaseState();
}

class _LightDarkButtonShowcaseState extends State<_LightDarkButtonShowcase> {
  int _phase = 0; // 0 = idle, 1 = loading, 2 = success

  Future<void> _cycleSaveState() async {
    if (_phase != 0) return;
    setState(() => _phase = 1);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _phase = 2);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _phase = 0);
  }

  @override
  Widget build(BuildContext context) {
    return ArcaTheme(
      colors: widget.scheme,
      child: Container(
        width: 270,
        padding: const EdgeInsets.all(ArcaSpacing.md),
        decoration: BoxDecoration(
          color: widget.scheme.background,
          borderRadius: ArcaRadii.md,
          border: Border.all(color: widget.scheme.borderSubtle),
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Text(
              widget.title,
              style: ArcaTypography.label.copyWith(
                color: widget.scheme.textMuted,
              ),
            ),
            const SizedBox(height: ArcaSpacing.sm),
            ArcaButton(
              label: _phase == 2 ? 'Saved to Vault' : 'Save Record',
              isLoading: _phase == 1,
              isSuccess: _phase == 2,
              onPressed: _cycleSaveState,
            ),
            const SizedBox(height: ArcaSpacing.xs),
            ArcaButton(
              label: 'Scan Document',
              variant: .tonal,
              onPressed: () {},
            ),
            const SizedBox(height: ArcaSpacing.xs),
            ArcaButton(
              label: 'Export Summary',
              variant: .secondary,
              onPressed: () {},
            ),
            const SizedBox(height: ArcaSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: ArcaButton(
                    label: 'Delete',
                    variant: .destructive,
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: ArcaSpacing.xs),
                ArcaIconButton(
                  icon: const _PreviewGlyph('+'),
                  semanticsLabel: 'Add item',
                  variant: .secondary,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: ArcaSpacing.xs),
            ArcaButton(
              label: 'Cancel',
              variant: .ghost,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class const _LightDarkControlsShowcase({
  required final String title,
  required final ArcaColorScheme scheme,
}) extends StatefulWidget {
  @override
  State<_LightDarkControlsShowcase> createState() => _LightDarkControlsShowcaseState();
}

class _LightDarkControlsShowcaseState extends State<_LightDarkControlsShowcase> {
  String _unit = 'mg/dL';
  int _dosage = 50;

  @override
  Widget build(BuildContext context) {
    return ArcaTheme(
      colors: widget.scheme,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(ArcaSpacing.md),
        decoration: BoxDecoration(
          color: widget.scheme.background,
          borderRadius: ArcaRadii.md,
          border: Border.all(color: widget.scheme.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Text(
              widget.title,
              style: ArcaTypography.label.copyWith(
                color: widget.scheme.textMuted,
              ),
            ),
            const SizedBox(height: ArcaSpacing.sm),
            ArcaSegmentedControl<String>(
              selectedValue: _unit,
              onChanged: (value) => setState(() => _unit = value),
              segments: const [
                ArcaSegment(value: 'mg/dL', label: 'mg/dL'),
                ArcaSegment(value: 'mmol/L', label: 'mmol/L'),
              ],
            ),
            const SizedBox(height: ArcaSpacing.md),
            ArcaStepper(
              value: _dosage,
              min: 10,
              max: 200,
              step: 10,
              unit: 'mg',
              semanticsLabel: 'Dosage',
              onChanged: (value) => setState(() => _dosage = value),
            ),
          ],
        ),
      ),
    );
  }
}

class const _LightDarkProgressShowcase({
  required final String title,
  required final ArcaColorScheme scheme,
}) extends StatefulWidget {
  @override
  State<_LightDarkProgressShowcase> createState() => _LightDarkProgressShowcaseState();
}

class _LightDarkProgressShowcaseState extends State<_LightDarkProgressShowcase> {
  double _progress = 0.5;

  @override
  Widget build(BuildContext context) {
    return ArcaTheme(
      colors: widget.scheme,
      child: Container(
        width: 270,
        padding: const EdgeInsets.all(ArcaSpacing.md),
        decoration: BoxDecoration(
          color: widget.scheme.background,
          borderRadius: ArcaRadii.md,
          border: Border.all(color: widget.scheme.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            Text(
              widget.title,
              style: ArcaTypography.label.copyWith(
                color: widget.scheme.textMuted,
              ),
            ),
            const SizedBox(height: ArcaSpacing.sm),
            ArcaProgressBar(
              value: _progress,
              label: 'Vault Encryption',
              showPercentage: true,
            ),
            const SizedBox(height: ArcaSpacing.md),
            ArcaProgressBar(
              value: _progress,
              segments: 4,
              label: 'Onboarding Steps',
            ),
            const SizedBox(height: ArcaSpacing.md),
            const ArcaProgressBar(
              value: null,
              label: 'Scanning Document',
            ),
            const SizedBox(height: ArcaSpacing.md),
            ArcaButton(
              label: 'Advance +25%',
              variant: .tonal,
              size: .compact,
              onPressed: () => setState(() {
                _progress = _progress >= 1.0 ? 0.25 : (_progress + 0.25);
              }),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(
  name: 'Bottom Sheet',
  group: 'System Overlays',
  wrapper: arcaPreviewWrapper,
)
Widget previewArcaBottomSheet() => SizedBox(
  width: 340,
  child: ArcaBottomSheet(
    title: 'Record Options',
    subtitle: 'Stored locally in your private vault.',
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        ArcaButton(
          label: 'Export PDF',
          variant: .secondary,
          onPressed: () {},
        ),
        const SizedBox(height: ArcaSpacing.xs),
        ArcaButton(
          label: 'Done',
          onPressed: () {},
        ),
      ],
    ),
  ),
);

@Preview(
  name: 'Menu',
  group: 'System Overlays',
  wrapper: arcaPreviewWrapper,
)
Widget previewArcaMenu() => ArcaMenu<String>(
  selectedValue: 'edit',
  onSelected: (_) {},
  items: const [
    ArcaMenuItem(value: 'edit', label: 'Edit Record'),
    ArcaMenuItem(value: 'share', label: 'Export Summary'),
    ArcaMenuItem(
      value: 'archive',
      label: 'Archive (Unavailable)',
      enabled: false,
    ),
    ArcaMenuItem(
      value: 'delete',
      label: 'Delete Record',
      isDestructive: true,
    ),
  ],
);
