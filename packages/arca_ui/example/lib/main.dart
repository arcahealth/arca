import 'package:arca_ui/arca_ui.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const ArcaUIGalleryApp());
}

enum _GalleryTab { foundations, actions, controls, status, layout }

enum _ThemePreset {
  obsidian('Obsidian'),
  sage('Sage'),
  indigo('Indigo'),
  teal('Teal');

  const _ThemePreset(this.label);
  final String label;
}

class ArcaUIGalleryApp extends StatefulWidget {
  const ArcaUIGalleryApp({super.key});

  @override
  State<ArcaUIGalleryApp> createState() => _ArcaUIGalleryAppState();
}

class _ArcaUIGalleryAppState extends State<ArcaUIGalleryApp> {
  bool _isDark = false;
  _ThemePreset _themePreset = .obsidian;
  ArcaMotionIntensity _motionIntensity = ArcaUIControls.motionIntensity;
  _GalleryTab _activeTab = .foundations;

  ArcaColorScheme get _colors => switch ((_themePreset, _isDark)) {
    (.obsidian, false) => ArcaColorScheme.light,
    (.obsidian, true) => ArcaColorScheme.dark,
    (.sage, false) => ArcaColorScheme.sageLight,
    (.sage, true) => ArcaColorScheme.sageDark,
    (.indigo, false) => ArcaColorScheme.indigoLight,
    (.indigo, true) => ArcaColorScheme.indigoDark,
    (.teal, false) => ArcaColorScheme.tealLight,
    (.teal, true) => ArcaColorScheme.tealDark,
  };

  void _setMotionIntensity(ArcaMotionIntensity intensity) {
    setState(() {
      _motionIntensity = intensity;
      ArcaUIControls.motionIntensity = intensity;
      ArcaUIControls.enableAnimations = intensity != .off;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ArcaTheme(
      colors: _colors,
      child: WidgetsApp(
        color: _colors.primary,
        debugShowCheckedModeBanner: false,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: ArcaScaffold(
          header: ArcaHeader(
            title: 'Arca UI Gallery',
            subtitle: 'Isolated component showcase',
            trailing: Row(
              mainAxisSize: .min,
              children: [
                SizedBox(
                  width: 220,
                  child: ArcaSegmentedControl<ArcaMotionIntensity>(
                    selectedValue: _motionIntensity,
                    onChanged: _setMotionIntensity,
                    segments: const [
                      ArcaSegment(value: .off, label: 'Off'),
                      ArcaSegment(value: .reduced, label: 'Reduced'),
                      ArcaSegment(value: .full, label: 'Full'),
                    ],
                  ),
                ),
                const SizedBox(width: ArcaSpacing.xs),
                Builder(
                  builder: (menuContext) => ArcaButton(
                    label: '${_themePreset.label} ▾',
                    variant: .secondary,
                    size: .compact,
                    semanticsLabel: 'Select color scheme',
                    onPressed: () async {
                      final box = menuContext.findRenderObject() as RenderBox?;
                      final rect = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
                      final selected = await showArcaMenu<_ThemePreset>(
                        context: menuContext,
                        anchorRect: rect,
                        selectedValue: _themePreset,
                        items: [
                          for (final preset in _ThemePreset.values) ArcaMenuItem(value: preset, label: preset.label),
                        ],
                      );
                      if (selected != null && mounted) {
                        setState(() => _themePreset = selected);
                      }
                    },
                  ),
                ),
                const SizedBox(width: ArcaSpacing.xs),
                ArcaButton(
                  label: _isDark ? 'Light' : 'Dark',
                  variant: .secondary,
                  size: .compact,
                  onPressed: () => setState(() => _isDark = !_isDark),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(ArcaSpacing.md),
            child: switch (_activeTab) {
              .foundations => const _FoundationsTab(),
              .actions => const _ActionsTab(),
              .controls => const _ControlsTab(),
              .status => const _StatusTab(),
              .layout => const _LayoutTab(),
            },
          ),
          navigationBar: ArcaNavigationBar(
            selectedIndex: _activeTab.index,
            onSelected: (index) => setState(
              () => _activeTab = _GalleryTab.values[index],
            ),
            items: const [
              ArcaNavigationItem(
                label: 'Foundations',
                icon: _TabGlyph('Aa'),
              ),
              ArcaNavigationItem(
                label: 'Actions',
                icon: _TabGlyph('Btn'),
              ),
              ArcaNavigationItem(
                label: 'Controls',
                icon: _TabGlyph('Ctl'),
              ),
              ArcaNavigationItem(
                label: 'Status',
                icon: _TabGlyph('Sts'),
              ),
              ArcaNavigationItem(
                label: 'Layout',
                icon: _TabGlyph('Lyt'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _TabGlyph(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(text, style: ArcaTypography.labelSmall);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Text(
          title,
          style: ArcaTypography.labelSmall.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: ArcaSpacing.xs),
        child,
        const SizedBox(height: ArcaSpacing.lg),
      ],
    );
  }
}

class _FoundationsTab extends StatelessWidget {
  const _FoundationsTab();

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final swatches = [
      ('Background', colors.background),
      ('Surface', colors.surface),
      ('Subtle', colors.surfaceSubtle),
      ('Primary', colors.primary),
      ('Success', colors.success),
      ('Warning', colors.warning),
      ('Danger', colors.danger),
    ];

    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        _Section(
          title: 'TYPOGRAPHY',
          child: ArcaCard(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text(
                  'Health Vault',
                  style: ArcaTypography.display.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: ArcaSpacing.xs),
                Text(
                  'Recent Lab Results',
                  style: ArcaTypography.headline.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: ArcaSpacing.xs),
                Text(
                  '128 / 82 mmHg • Tabular Numerals',
                  style: ArcaTypography.metricLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: ArcaSpacing.xs),
                Text(
                  'All clinical records remain encrypted on-device.',
                  style: ArcaTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        _Section(
          title: 'COLOR SCHEME',
          child: Wrap(
            spacing: ArcaSpacing.sm,
            runSpacing: ArcaSpacing.sm,
            children: [
              for (final (name, color) in swatches)
                ArcaCard(
                  padding: const EdgeInsets.all(ArcaSpacing.sm),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: ArcaRadii.xs,
                          border: Border.all(color: colors.border),
                        ),
                      ),
                      const SizedBox(width: ArcaSpacing.xs),
                      Text(
                        name,
                        style: ArcaTypography.labelSmall.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionsTab extends StatefulWidget {
  const _ActionsTab();

  @override
  State<_ActionsTab> createState() => _ActionsTabState();
}

class _ActionsTabState extends State<_ActionsTab> {
  bool _isLoading = false;
  bool _isSuccess = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        _Section(
          title: 'BUTTON VARIANTS',
          child: Wrap(
            spacing: ArcaSpacing.sm,
            runSpacing: ArcaSpacing.sm,
            children: [
              ArcaButton(label: 'Primary', onPressed: () {}),
              ArcaButton(label: 'Secondary', variant: .secondary, onPressed: () {}),
              ArcaButton(label: 'Tonal', variant: .tonal, onPressed: () {}),
              ArcaButton(label: 'Ghost', variant: .ghost, onPressed: () {}),
              ArcaButton(label: 'Destructive', variant: .destructive, onPressed: () {}),
              const ArcaButton(label: 'Disabled', onPressed: null),
            ],
          ),
        ),
        _Section(
          title: 'BUTTON SIZES',
          child: Wrap(
            spacing: ArcaSpacing.sm,
            runSpacing: ArcaSpacing.sm,
            crossAxisAlignment: .center,
            children: [
              ArcaButton(label: 'Compact', size: .compact, onPressed: () {}),
              ArcaButton(label: 'Regular', size: .regular, onPressed: () {}),
              ArcaButton(label: 'Large', size: .large, onPressed: () {}),
            ],
          ),
        ),
        _Section(
          title: 'BUTTON STATES',
          child: Wrap(
            spacing: ArcaSpacing.sm,
            runSpacing: ArcaSpacing.sm,
            crossAxisAlignment: .center,
            children: [
              ArcaButton(
                label: 'Toggle Loading',
                isLoading: _isLoading,
                isSuccess: _isSuccess,
                onPressed: () => setState(() {
                  if (!_isLoading && !_isSuccess) {
                    _isLoading = true;
                  } else if (_isLoading) {
                    _isLoading = false;
                    _isSuccess = true;
                  } else {
                    _isSuccess = false;
                  }
                }),
              ),
              const ArcaButton(label: 'Loading', isLoading: true, onPressed: null),
              const ArcaButton(label: 'Success', isSuccess: true, onPressed: null),
            ],
          ),
        ),
        _Section(
          title: 'CAPSULE & EXPANDED CTAS',
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              ArcaButton(
                label: 'Get Started',
                size: .large,
                isExpanded: true,
                trailingBadge: true,
                trailingIcon: const Text('→'),
                onPressed: () {},
              ),
              const SizedBox(height: ArcaSpacing.sm),
              ArcaButton(
                label: 'Get Username',
                variant: .secondary,
                size: .large,
                isExpanded: true,
                trailingBadge: true,
                trailingIcon: const Text('→'),
                onPressed: () {},
              ),
            ],
          ),
        ),
        _Section(
          title: 'SURFACE & BUTTON CHARACTER (ZERO BLUR)',
          child: Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              const _FabricShowcaseRow(
                title: 'Pointer-Reactive Light',
                subtitle: 'Hover or press/drag to move the soft GPU spotlight and edge glow.',
                style: .reactive,
              ),
              const SizedBox(height: ArcaSpacing.md),
              const _FabricShowcaseRow(
                title: 'Atmospheric Silk Wash',
                subtitle: 'Multi-pole radial silk gradient with subtle luminous depth.',
                style: .atmospheric,
              ),
              const SizedBox(height: ArcaSpacing.md),
              const _FabricShowcaseRow(
                title: 'Aurora Mesh',
                subtitle: 'Curved 3-tone wellness wash blending warm peach and lavender.',
                style: .aurora,
              ),
              const SizedBox(height: ArcaSpacing.md),
              const _FabricShowcaseRow(
                title: 'Satin Ceramic',
                subtitle: 'Ultra-smooth studio-lit pillowed contour with zero grain.',
                style: .ceramic,
              ),
              const SizedBox(height: ArcaSpacing.md),
              const _FabricShowcaseRow(
                title: 'Edge-Lit Halo',
                subtitle: 'Calm matte center with a soft chromatic corner aura.',
                style: .halo,
              ),
            ],
          ),
        ),
        _Section(
          title: 'ICON BUTTONS',
          child: Wrap(
            spacing: ArcaSpacing.sm,
            runSpacing: ArcaSpacing.sm,
            crossAxisAlignment: .center,
            children: [
              ArcaIconButton(
                icon: const Text('+'),
                size: .compact,
                semanticsLabel: 'Compact add',
                onPressed: () {},
              ),
              ArcaIconButton(
                icon: const Text('+'),
                semanticsLabel: 'Add record',
                onPressed: () {},
              ),
              ArcaIconButton(
                icon: const Text('+'),
                variant: .primary,
                size: .large,
                semanticsLabel: 'Primary large add',
                onPressed: () {},
              ),
              ArcaIconButton(
                icon: const Text('🔔'),
                semanticsLabel: 'Notifications',
                showBadge: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ControlsTab extends StatefulWidget {
  const _ControlsTab();

  @override
  State<_ControlsTab> createState() => _ControlsTabState();
}

class _ControlsTabState extends State<_ControlsTab> {
  bool _biometricLock = true;
  bool _haptics = ArcaUIControls.enableHapticFeedback;
  String _unit = 'mg/dL';
  int _dosage = 50;
  final _nameController = TextEditingController(text: 'Avery Morgan');
  final _dobController = TextEditingController(text: '1991-04');

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        _Section(
          title: 'SWITCHES',
          child: ArcaCard(
            child: Column(
              mainAxisSize: .min,
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text(
                      'Biometric Vault Lock',
                      style: ArcaTypography.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    ArcaSwitch(
                      value: _biometricLock,
                      semanticsLabel: 'Biometric Vault Lock',
                      onChanged: (v) => setState(() => _biometricLock = v),
                    ),
                  ],
                ),
                const ArcaDivider(),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text(
                      'Haptic Feedback',
                      style: ArcaTypography.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    ArcaSwitch(
                      value: _haptics,
                      semanticsLabel: 'Haptic Feedback',
                      onChanged: (v) => setState(() {
                        _haptics = v;
                        ArcaUIControls.enableHapticFeedback = v;
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _Section(
          title: 'SEGMENTED CONTROL & STEPPER',
          child: Wrap(
            spacing: ArcaSpacing.md,
            runSpacing: ArcaSpacing.md,
            crossAxisAlignment: .center,
            children: [
              SizedBox(
                width: 240,
                child: ArcaSegmentedControl<String>(
                  selectedValue: _unit,
                  onChanged: (v) => setState(() => _unit = v),
                  segments: const [
                    ArcaSegment(value: 'mg/dL', label: 'mg/dL'),
                    ArcaSegment(value: 'mmol/L', label: 'mmol/L'),
                  ],
                ),
              ),
              ArcaStepper(
                value: _dosage,
                min: 10,
                max: 200,
                step: 10,
                unit: 'mg',
                semanticsLabel: 'Dosage',
                onChanged: (v) => setState(() => _dosage = v),
              ),
            ],
          ),
        ),
        _Section(
          title: 'TEXT FIELDS',
          child: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: .min,
              children: [
                ArcaTextField(
                  controller: _nameController,
                  label: 'PATIENT NAME',
                  hintText: 'Enter full name',
                  helperText: 'Encrypted on-device',
                ),
                const SizedBox(height: ArcaSpacing.md),
                ArcaTextField(
                  controller: _dobController,
                  label: 'DATE OF BIRTH',
                  errorText: 'Expected YYYY-MM-DD',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusTab extends StatefulWidget {
  const _StatusTab();

  @override
  State<_StatusTab> createState() => _StatusTabState();
}

class _StatusTabState extends State<_StatusTab> {
  double _progress = 0.5;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        _Section(
          title: 'BADGES',
          child: const Wrap(
            spacing: ArcaSpacing.xs,
            runSpacing: ArcaSpacing.xs,
            children: [
              ArcaBadge(label: 'NORMAL', variant: .normal),
              ArcaBadge(label: 'ELEVATED', variant: .warning),
              ArcaBadge(label: 'CRITICAL', variant: .critical),
              ArcaBadge(label: 'SYNCING', variant: .info),
              ArcaBadge(label: 'STATIC', variant: .neutral, pulse: false),
            ],
          ),
        ),
        _Section(
          title: 'PROGRESS BARS',
          child: SizedBox(
            width: 380,
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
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
        ),
      ],
    );
  }
}

class _LayoutTab extends StatelessWidget {
  const _LayoutTab();

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        _Section(
          title: 'CARD',
          child: SizedBox(
            width: 380,
            child: ArcaCard(
              onTap: () {},
              semanticsLabel: 'Lipid Panel Card',
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Text(
                        'LIPID PANEL',
                        style: ArcaTypography.labelSmall.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const ArcaBadge(
                        label: 'NORMAL',
                        variant: .normal,
                        pulse: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: ArcaSpacing.sm),
                  Text(
                    'Cholesterol Total: 182 mg/dL',
                    style: ArcaTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _Section(
          title: 'DIVIDER',
          child: SizedBox(
            width: 380,
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text(
                  'Default hairline (1px)',
                  style: ArcaTypography.labelSmall.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const ArcaDivider(),
                Text(
                  'Custom thickness (2px) & border color',
                  style: ArcaTypography.labelSmall.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                ArcaDivider(
                  thickness: 2.0,
                  color: colors.border,
                ),
              ],
            ),
          ),
        ),
        _Section(
          title: 'BOTTOM BAR',
          child: SizedBox(
            width: 380,
            child: ArcaBottomBar(
              leading: ArcaButton(
                label: 'Back',
                variant: .secondary,
                onPressed: () {},
              ),
              trailing: ArcaButton(
                label: 'Continue',
                onPressed: () {},
              ),
            ),
          ),
        ),
        _Section(
          title: 'SYSTEM OVERLAYS',
          child: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            children: [
              Wrap(
                spacing: ArcaSpacing.sm,
                runSpacing: ArcaSpacing.sm,
                children: [
                  ArcaButton(
                    label: 'Open Bottom Sheet',
                    variant: .secondary,
                    onPressed: () => showArcaBottomSheet<void>(
                      context: context,
                      title: 'Lab Record Details',
                      subtitle: 'Processed 100% on-device.',
                      builder: (sheetContext) => Column(
                        mainAxisSize: .min,
                        crossAxisAlignment: .stretch,
                        children: [
                          Text(
                            'Cholesterol Total: 182 mg/dL (Normal)',
                            style: ArcaTypography.bodyMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: ArcaSpacing.md),
                          ArcaButton(
                            label: 'Close',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Builder(
                    builder: (buttonContext) => ArcaButton(
                      label: 'Open Menu',
                      variant: .tonal,
                      onPressed: () {
                        final box = buttonContext.findRenderObject() as RenderBox?;
                        final rect = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
                        showArcaMenu<String>(
                          context: buttonContext,
                          anchorRect: rect,
                          selectedValue: 'edit',
                          items: const [
                            ArcaMenuItem(value: 'edit', label: 'Edit Entry'),
                            ArcaMenuItem(value: 'export', label: 'Export PDF'),
                            ArcaMenuItem(
                              value: 'delete',
                              label: 'Delete Entry',
                              isDestructive: true,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ArcaSpacing.md),
              ArcaMenu<String>(
                selectedValue: 'edit',
                onSelected: (_) {},
                items: const [
                  ArcaMenuItem(value: 'edit', label: 'Edit Entry'),
                  ArcaMenuItem(value: 'export', label: 'Export PDF'),
                  ArcaMenuItem(
                    value: 'delete',
                    label: 'Delete Entry',
                    isDestructive: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class const _FabricShowcaseRow({
  required final String title,
  required final String subtitle,
  required final ArcaFabricStyle style,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);

    return ArcaFabric(
      style: style,
      padding: const EdgeInsets.all(ArcaSpacing.md),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          Text(
            title,
            style: ArcaTypography.title.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: ArcaSpacing.xxs),
          Text(
            subtitle,
            style: ArcaTypography.bodyMedium.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: ArcaSpacing.md),
          Wrap(
            spacing: ArcaSpacing.sm,
            runSpacing: ArcaSpacing.sm,
            crossAxisAlignment: .center,
            children: [
              ArcaButton(
                label: title,
                variant: .fabric,
                fabricStyle: style,
                onPressed: () {},
              ),
              ArcaIconButton(
                icon: const Text('←'),
                variant: .fabric,
                fabricStyle: style,
                semanticsLabel: '$title back',
                onPressed: () {},
              ),
              ArcaIconButton(
                icon: const Text('+'),
                variant: .fabric,
                fabricStyle: style,
                size: .large,
                semanticsLabel: '$title add',
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: ArcaSpacing.sm),
          ArcaButton(
            label: 'Continue with $title',
            variant: .fabric,
            fabricStyle: style,
            size: .large,
            isExpanded: true,
            trailingBadge: true,
            trailingIcon: const Text('→'),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
