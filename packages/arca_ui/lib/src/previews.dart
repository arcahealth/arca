import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

import 'preview_sizes.dart';
import 'tokens/tokens.dart';
import 'widgets/widgets.dart';

/// Shared dark-surface wrapper for Arca UI widget previews.
Widget arcaPreviewWrapper(Widget child) => Directionality(
  textDirection: .ltr,
  child: ColoredBox(
    color: ArcaColors.background,
    child: Padding(
      padding: const EdgeInsets.all(ArcaSpacing.md),
      child: child,
    ),
  ),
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
Widget previewArcaButtons() => Column(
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
);

@Preview(name: 'Card', group: 'Surfaces', wrapper: arcaPreviewWrapper)
Widget previewArcaCard() => ArcaCard(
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
