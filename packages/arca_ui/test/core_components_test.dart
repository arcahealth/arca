import 'dart:ui' show Tristate;

import 'package:arca_ui/arca_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Core Components (Step 3)', () {
    testWidgets('ArcaCard adapts to ArcaTheme and triggers onTap with button semantics', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Center(
              child: ArcaCard(
                semanticsLabel: 'Lipid Panel Card',
                onTap: () => tapped = true,
                child: const Text('Lipid Panel'),
              ),
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(ArcaCard));
      expect(semantics.label, contains('Lipid Panel Card'));

      await tester.tap(find.byType(ArcaCard));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('ArcaDivider renders with theme borderSubtle by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Center(
              child: SizedBox(width: 200, child: ArcaDivider()),
            ),
          ),
        ),
      );

      final coloredBox = tester.widget<ColoredBox>(find.byType(ColoredBox));
      expect(coloredBox.color, ArcaColorScheme.light.borderSubtle);
    });

    testWidgets('ArcaTextField displays label, hint, helper, error, and updates text', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Center(
              child: SizedBox(
                width: 300,
                child: ArcaTextField(
                  controller: controller,
                  label: 'FULL NAME',
                  hintText: 'Enter name',
                  helperText: 'Encrypted locally',
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('FULL NAME'), findsOneWidget);
      expect(find.text('Enter name'), findsOneWidget);
      expect(find.text('Encrypted locally'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'Alex');
      await tester.pump();
      expect(controller.text, 'Alex');
      expect(find.text('Enter name'), findsNothing);

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Center(
              child: SizedBox(
                width: 300,
                child: ArcaTextField(
                  controller: controller,
                  label: 'FULL NAME',
                  helperText: 'Encrypted locally',
                  errorText: 'Required field',
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Required field'), findsOneWidget);
      expect(find.text('Encrypted locally'), findsNothing);
    });

    testWidgets('ArcaSwitch enforces 48x48dp hit target, toggled semantics, and toggles', (
      tester,
    ) async {
      var value = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.dark,
            child: StatefulBuilder(
              builder: (context, setState) => Center(
                child: ArcaSwitch(
                  value: value,
                  semanticsLabel: 'Biometric Lock',
                  onChanged: (next) => setState(() => value = next),
                ),
              ),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(ArcaSwitch));
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.height, greaterThanOrEqualTo(48.0));

      final semantics = tester.getSemantics(find.byType(ArcaSwitch));
      expect(semantics.label, 'Biometric Lock');
      expect(semantics.flagsCollection.isToggled, Tristate.isFalse);

      await tester.tap(find.byType(ArcaSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);

      final updatedSemantics = tester.getSemantics(find.byType(ArcaSwitch));
      expect(updatedSemantics.flagsCollection.isToggled, Tristate.isTrue);
    });

    testWidgets('ArcaButton supports isExpanded, trailingBadge, and theme presets', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.indigoLight,
            child: Center(
              child: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    ArcaButton(
                      label: 'Get Started',
                      isExpanded: true,
                      trailingBadge: true,
                      trailingIcon: const Text('→'),
                      onPressed: () => tapped = true,
                    ),
                    const SizedBox(height: ArcaSpacing.sm),
                    ArcaIconButton(
                      icon: const Text('+'),
                      semanticsLabel: 'Add',
                      size: .compact,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final buttonSize = tester.getSize(find.byType(ArcaButton));
      expect(buttonSize.width, 300.0);
      expect(buttonSize.height, greaterThanOrEqualTo(48.0));

      final iconButtonSize = tester.getSize(find.byType(ArcaIconButton));
      expect(iconButtonSize.width, greaterThanOrEqualTo(48.0));
      expect(iconButtonSize.height, greaterThanOrEqualTo(48.0));

      await tester.tap(find.byType(ArcaButton));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });
  });
}
