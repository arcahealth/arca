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
          title: 'AMBIENT RADIOSITY & CHROMATIC BOUNCE',
          child: const _ChromaticBounceShowcase(),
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

class _ChromaticBounceShowcase extends StatefulWidget {
  const _ChromaticBounceShowcase();

  @override
  State<_ChromaticBounceShowcase> createState() => _ChromaticBounceShowcaseState();
}

class _ChromaticBounceShowcaseState extends State<_ChromaticBounceShowcase> {
  double _falloffRadius = 48.0;
  double _reflectivity = 0.36;
  double _rimIntensity = 0.62;
  double _bevelWidth = 10.0;
  Offset _lanternOffset = Offset.zero;
  int _lanternSwatchIndex = 0;
  ChromaticBounceMode _bounceMode = .combined;

  static const _neighborSwatches = <(String label, Color color)>[
    ('Amber Pulse', Color(0xFFFF7A3D)),
    ('Cyan Bio', Color(0xFF00C2D1)),
    ('Rose Lab', Color(0xFFE84A7F)),
    ('Emerald Vital', Color(0xFF1BB874)),
    ('Violet Scan', Color(0xFF7B61FF)),
    ('Solar Gold', Color(0xFFF5B700)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final liveMaterial = ArcaSurfaceMaterial.chromeBar.copyWith(
      falloffRadius: _falloffRadius,
      reflectivity: _reflectivity,
      rimIntensity: _rimIntensity,
      bevelWidth: _bevelWidth,
    );
    final lanternColor = _neighborSwatches[_lanternSwatchIndex].$2;

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        // Live shader parameter sliders in a calm static container
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: ArcaRadii.md,
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ArcaSpacing.md),
            child: Column(
              crossAxisAlignment: .stretch,
              mainAxisSize: .min,
              children: [
                Text(
                  'Live Lantern Controls',
                  style: ArcaTypography.title.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: ArcaSpacing.xs),
                _BounceSlider(
                  label: 'Falloff Radius',
                  valueLabel: '${_falloffRadius.round()} px',
                  value: _falloffRadius,
                  min: 14.0,
                  max: 120.0,
                  onChanged: (v) => setState(() => _falloffRadius = v),
                ),
                _BounceSlider(
                  label: 'Reflectivity',
                  valueLabel: _reflectivity.toStringAsFixed(2),
                  value: _reflectivity,
                  min: 0.0,
                  max: 0.85,
                  onChanged: (v) => setState(() => _reflectivity = v),
                ),
                _BounceSlider(
                  label: 'Rim Intensity',
                  valueLabel: _rimIntensity.toStringAsFixed(2),
                  value: _rimIntensity,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (v) => setState(() => _rimIntensity = v),
                ),
                _BounceSlider(
                  label: 'Bevel Width',
                  valueLabel: '${_bevelWidth.round()} px',
                  value: _bevelWidth,
                  min: 2.0,
                  max: 24.0,
                  onChanged: (v) => setState(() => _bevelWidth = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ArcaSpacing.md),

        // 1. 250x250 Square + Draggable 5 px Lantern + 3-Mode Selector (Contained / Fallthrough / Combined)
        ChromaticLightScope(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: ArcaRadii.md,
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Padding(
              padding: const EdgeInsets.all(ArcaSpacing.md),
              child: Column(
                crossAxisAlignment: .stretch,
                mainAxisSize: .min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '250×250 Container + 5 px Lantern',
                          style: ArcaTypography.title.copyWith(color: colors.textPrimary),
                        ),
                      ),
                      ArcaButton(
                        label: 'Center',
                        variant: .secondary,
                        size: .compact,
                        onPressed: () => setState(() => _lanternOffset = Offset.zero),
                      ),
                    ],
                  ),
                  const SizedBox(height: ArcaSpacing.xs),
                  ArcaSegmentedControl<ChromaticBounceMode>(
                    selectedValue: _bounceMode,
                    onChanged: (mode) => setState(() => _bounceMode = mode),
                    segments: const [
                      ArcaSegment(value: .contained, label: 'Contained'),
                      ArcaSegment(value: .fallthrough, label: 'Fallthrough'),
                      ArcaSegment(value: .combined, label: 'Combined'),
                    ],
                  ),
                  const SizedBox(height: ArcaSpacing.xs),
                  Text(
                    switch (_bounceMode) {
                      .contained => 'Contained: only the inner 5 px lantern radiates outward up to falloffRadius or the container boundary.',
                      .fallthrough =>
                        'Fallthrough: only the outer cyan ring bleeds inward across the container boundary.',
                      .combined => 'Combined: inner lantern radiates outward while outer cyan light falls inward; where they meet, both colors converge.',
                    },
                    style: ArcaTypography.bodyMedium.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: ArcaSpacing.sm),
                  Wrap(
                    spacing: ArcaSpacing.xs,
                    runSpacing: ArcaSpacing.xs,
                    children: [
                      for (var i = 0; i < _neighborSwatches.length; i++)
                        GestureDetector(
                          onTap: () => setState(() => _lanternSwatchIndex = i),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _neighborSwatches[i].$2,
                              borderRadius: ArcaRadii.pill,
                              border: Border.all(
                                color: i == _lanternSwatchIndex ? colors.textPrimary : const Color(0x00000000),
                                width: 2.0,
                              ),
                            ),
                            child: const SizedBox(width: 24.0, height: 24.0),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: ArcaSpacing.md),
                  Center(
                    child: ChromaticEmitter(
                      color: const Color(0xFF00C2D1),
                      borderRadius: ArcaRadii.lg,
                      falloffRadius: _falloffRadius,
                      isEnclosing: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C2D1).withValues(alpha: 0.18),
                          borderRadius: ArcaRadii.lg,
                          border: Border.all(color: const Color(0xFF00C2D1), width: 1.5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: GestureDetector(
                            behavior: .opaque,
                            onPanDown: (d) => _updateLanternFromLocal(d.localPosition),
                            onPanUpdate: (d) => _updateLanternFromLocal(d.localPosition),
                            child: SizedBox(
                              width: 250.0,
                              height: 250.0,
                              child: ChromaticBounce(
                                material: liveMaterial,
                                mode: _bounceMode,
                                borderRadius: ArcaRadii.md,
                                child: Stack(
                                  clipBehavior: .none,
                                  children: [
                                    Positioned(
                                      left: 125.0 + _lanternOffset.dx - 2.5,
                                      top: 125.0 + _lanternOffset.dy - 2.5,
                                      child: ChromaticEmitter(
                                        color: lanternColor,
                                        borderRadius: ArcaRadii.pill,
                                        intensity: 1.0,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: lanternColor,
                                            borderRadius: ArcaRadii.pill,
                                          ),
                                          child: const SizedBox(width: 5.0, height: 5.0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: ArcaSpacing.md),

        // 2. Button Example ("FooBar" + Colored Icon Container from IMG_1852)
        ChromaticLightScope(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: ArcaRadii.md,
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Padding(
              padding: const EdgeInsets.all(ArcaSpacing.md),
              child: Column(
                crossAxisAlignment: .stretch,
                mainAxisSize: .min,
                children: [
                  Text(
                    'Button Example (FooBar + Colored Icon Container)',
                    style: ArcaTypography.title.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: ArcaSpacing.xxs),
                  Text(
                    'Only the right end and perimeter nearest the colored icon container catch subtle bounced light; the left label stays calm.',
                    style: ArcaTypography.bodyMedium.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: ArcaSpacing.sm),
                  ArcaButton(
                    label: 'FooBar',
                    variant: .bounce,
                    size: .large,
                    isExpanded: true,
                    trailingBadge: true,
                    trailingBadgeColor: const Color(0xFF7B61FF),
                    trailingIcon: const Text('→'),
                    material: liveMaterial,
                    onPressed: () {},
                  ),
                  const SizedBox(height: ArcaSpacing.sm),
                  ArcaButton(
                    label: 'FooBar Coral',
                    variant: .bounce,
                    size: .large,
                    isExpanded: true,
                    trailingBadge: true,
                    trailingBadgeColor: const Color(0xFFFF7A3D),
                    trailingIcon: const Text('→'),
                    material: liveMaterial,
                    onPressed: () {},
                  ),
                  const SizedBox(height: ArcaSpacing.sm),
                  ArcaButton(
                    label: 'FooBar Emerald',
                    variant: .bounce,
                    size: .large,
                    isExpanded: true,
                    trailingBadge: true,
                    trailingBadgeColor: const Color(0xFF1BB874),
                    trailingIcon: const Text('→'),
                    material: liveMaterial,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: ArcaSpacing.md),

        // 3. Scrollable colorful items moving behind & past a floating ChromaticBounce container
        ChromaticLightScope(
          child: SizedBox(
            height: 196.0,
            child: Stack(
              alignment: .center,
              children: [
                ListView.separated(
                  scrollDirection: .horizontal,
                  itemCount: _neighborSwatches.length * 2,
                  separatorBuilder: (_, _) => const SizedBox(width: ArcaSpacing.sm),
                  itemBuilder: (context, index) {
                    final (label, swatch) = _neighborSwatches[index % _neighborSwatches.length];
                    final nextSwatch = _neighborSwatches[(index + 1) % _neighborSwatches.length].$2;
                    return ChromaticEmitter(
                      color: swatch,
                      borderRadius: ArcaRadii.md,
                      falloffRadius: _falloffRadius,
                      child: SizedBox(
                        width: 128.0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: .topLeft,
                              end: .bottomRight,
                              colors: [swatch, nextSwatch],
                            ),
                            borderRadius: ArcaRadii.md,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(ArcaSpacing.sm),
                            child: Column(
                              crossAxisAlignment: .start,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(
                                  '0${index + 1}',
                                  style: ArcaTypography.caption.copyWith(
                                    color: const Color(0xFFFFFFFF),
                                    fontWeight: .w700,
                                  ),
                                ),
                                Text(
                                  label,
                                  style: ArcaTypography.label.copyWith(
                                    color: const Color(0xFFFFFFFF),
                                    fontWeight: .w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ArcaSpacing.lg),
                  child: ChromaticBounce(
                    material: liveMaterial.copyWith(
                      reflectivity: (_reflectivity + 0.10).clamp(0.0, 0.90),
                      rimIntensity: (_rimIntensity + 0.10).clamp(0.0, 1.0),
                    ),
                    padding: const EdgeInsets.all(ArcaSpacing.md),
                    child: Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .stretch,
                      children: [
                        Text(
                          'Scroll Cards Behind',
                          style: ArcaTypography.title.copyWith(
                            color: colors.textPrimary,
                            fontWeight: .w700,
                          ),
                        ),
                        const SizedBox(height: ArcaSpacing.xxs),
                        Text(
                          'Drag the colorful thumbnails behind this surface to watch analytical linear-light bounce glide across it.',
                          style: ArcaTypography.bodyMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ArcaSpacing.md),

        // 4. Containerized Components (Outer Colored Container + Inner Card from IMG_1852)
        _BounceMaterialCard(
          title: 'Containerized Card (Amber / Cyan)',
          subtitle: 'Outer enclosing container bounces soft chromatic reflection along the card perimeter while keeping center calm.',
          material: liveMaterial,
          leftSwatch: _neighborSwatches[0].$2,
          rightSwatch: _neighborSwatches[1].$2,
          neighborChips: _neighborSwatches.sublist(0, 3),
        ),
        const SizedBox(height: ArcaSpacing.md),
        _BounceMaterialCard(
          title: 'Containerized Card (Rose / Emerald)',
          subtitle: 'Same chromeBar material catching contrasting rose & emerald perimeter bounce.',
          material: liveMaterial,
          leftSwatch: _neighborSwatches[2].$2,
          rightSwatch: _neighborSwatches[3].$2,
          neighborChips: _neighborSwatches.sublist(2, 5),
        ),
        const SizedBox(height: ArcaSpacing.md),
        _BounceMaterialCard(
          title: 'Containerized Card (Violet / Gold)',
          subtitle: 'Same chromeBar material diffusing complementary violet & gold tones around its bevel.',
          material: liveMaterial,
          leftSwatch: _neighborSwatches[4].$2,
          rightSwatch: _neighborSwatches[5].$2,
          neighborChips: _neighborSwatches.sublist(3, 6),
        ),
      ],
    );
  }

  void _updateLanternFromLocal(Offset localPosition) {
    final clampedX = (localPosition.dx - 125.0).clamp(-120.0, 120.0);
    final clampedY = (localPosition.dy - 125.0).clamp(-120.0, 120.0);
    setState(() => _lanternOffset = Offset(clampedX, clampedY));
  }
}

class const _BounceMaterialCard({
  required final String title,
  required final String subtitle,
  required final ArcaSurfaceMaterial material,
  required final Color leftSwatch,
  required final Color rightSwatch,
  required final List<(String, Color)> neighborChips,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);

    return ChromaticLightScope(
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          Wrap(
            spacing: ArcaSpacing.xs,
            runSpacing: ArcaSpacing.xs,
            children: [
              for (final (label, swatch) in neighborChips)
                ChromaticEmitter(
                  color: swatch,
                  borderRadius: ArcaRadii.pill,
                  falloffRadius: material.falloffRadius,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: swatch,
                      borderRadius: ArcaRadii.pill,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ArcaSpacing.sm,
                        vertical: ArcaSpacing.xxs,
                      ),
                      child: Text(
                        label,
                        style: ArcaTypography.labelSmall.copyWith(
                          color: const Color(0xFFFFFFFF),
                          fontWeight: .w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: ArcaSpacing.xs),
          ChromaticEmitter(
            color: Color.lerp(leftSwatch, rightSwatch, 0.5)!,
            borderRadius: ArcaRadii.lg,
            falloffRadius: material.falloffRadius,
            isEnclosing: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: .topLeft,
                  end: .bottomRight,
                  colors: [leftSwatch, rightSwatch],
                ),
                borderRadius: ArcaRadii.lg,
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: ArcaCard(
                  material: material,
                  borderColor: const Color(0x00000000),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    mainAxisSize: .min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: ArcaTypography.title.copyWith(color: colors.textPrimary),
                            ),
                          ),
                          const ArcaBadge(
                            label: 'Active',
                            variant: .info,
                          ),
                        ],
                      ),
                      const SizedBox(height: ArcaSpacing.xxs),
                      Text(
                        subtitle,
                        style: ArcaTypography.bodyMedium.copyWith(color: colors.textPrimary),
                      ),
                      const SizedBox(height: ArcaSpacing.md),
                      Wrap(
                        spacing: ArcaSpacing.sm,
                        runSpacing: ArcaSpacing.sm,
                        crossAxisAlignment: .center,
                        children: [
                          ArcaButton(
                            label: 'Action',
                            variant: .bounce,
                            trailingBadge: true,
                            trailingBadgeColor: leftSwatch,
                            trailingIcon: const Text('→'),
                            material: material,
                            onPressed: () {},
                          ),
                          ArcaIconButton(
                            icon: const Text('←'),
                            variant: .bounce,
                            material: material,
                            semanticsLabel: '$title back',
                            onPressed: () {},
                          ),
                          ArcaIconButton(
                            icon: const Text('+'),
                            variant: .bounce,
                            size: .large,
                            showBadge: true,
                            material: material,
                            semanticsLabel: '$title add',
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class const _BounceSlider({
  required final String label,
  required final String valueLabel,
  required final double value,
  required final double min,
  required final double max,
  required final ValueChanged<double> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ArcaSpacing.xxs),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(label, style: ArcaTypography.label.copyWith(color: colors.textSecondary)),
              Text(valueLabel, style: ArcaTypography.labelSmall.copyWith(color: colors.textPrimary)),
            ],
          ),
          const SizedBox(height: 4.0),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              void updateFromDx(double dx) {
                if (width <= 0.0) return;
                final next = min + (dx / width).clamp(0.0, 1.0) * (max - min);
                onChanged(next);
              }

              return GestureDetector(
                behavior: .opaque,
                onTapDown: (d) => updateFromDx(d.localPosition.dx),
                onHorizontalDragUpdate: (d) => updateFromDx(d.localPosition.dx),
                child: SizedBox(
                  height: 32.0,
                  child: Stack(
                    alignment: .centerLeft,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: ArcaRadii.pill,
                        ),
                        child: const SizedBox(width: double.infinity, height: 6.0),
                      ),
                      FractionallySizedBox(
                        widthFactor: fraction,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.info,
                            borderRadius: ArcaRadii.pill,
                          ),
                          child: const SizedBox(height: 6.0),
                        ),
                      ),
                      Positioned(
                        left: (fraction * (width - 18.0)).clamp(0.0, (width - 18.0).clamp(0.0, double.infinity)),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: ArcaRadii.pill,
                            border: Border.all(color: colors.info, width: 2.0),
                          ),
                          child: const SizedBox(width: 18.0, height: 18.0),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
