import 'package:arca_ui/arca_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(ArcaUIControls.reset);

  group('ArcaUIControls', () {
    test('resolves duration and scale according to motion intensity', () {
      const base = Duration(milliseconds: 200);

      expect(ArcaUIControls.resolveMotionIntensity(), ArcaMotionIntensity.full);
      expect(ArcaUIControls.resolveDuration(base), base);
      expect(ArcaUIControls.resolveScale(0.90), 0.90);

      ArcaUIControls.animationIntensity = .reduced;
      expect(
        ArcaUIControls.resolveMotionIntensity(),
        ArcaMotionIntensity.reduced,
      );
      expect(
        ArcaUIControls.resolveDuration(base),
        const Duration(milliseconds: 100),
      );
      expect(ArcaUIControls.resolveScale(0.90), closeTo(0.95, 1e-6));

      ArcaUIControls.animationIntensity = .off;
      expect(ArcaUIControls.resolveMotionIntensity(), ArcaMotionIntensity.off);
      expect(ArcaUIControls.resolveDuration(base), Duration.zero);
      expect(ArcaUIControls.resolveScale(0.90), 1.0);

      ArcaUIControls.animationIntensity = .full;
      ArcaUIControls.enableAnimations = false;
      expect(ArcaUIControls.animationsEnabled(), isFalse);
      expect(ArcaUIControls.resolveDuration(base), Duration.zero);
    });

    testWidgets('respects MediaQuery disableAnimations', (tester) async {
      late ArcaMotionIntensity resolved;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              resolved = ArcaUIControls.resolveMotionIntensity(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved, ArcaMotionIntensity.off);
    });

    testWidgets('gates HapticFeedback calls via enableHapticFeedback', (
      tester,
    ) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            calls.add(call.arguments as String? ?? '');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      ArcaUIControls.enableHapticFeedback = false;
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: Center(
            child: ArcaSwitch(
              value: false,
              semanticsLabel: 'Toggle',
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ArcaSwitch));
      await tester.pump();
      expect(calls, isEmpty);

      ArcaUIControls.enableHapticFeedback = true;
      await tester.tap(find.byType(ArcaSwitch));
      await tester.pump();
      expect(calls, isNotEmpty);
    });

    testWidgets('ArcaProgressBar snaps immediately when animations are off', (
      tester,
    ) async {
      ArcaUIControls.enableAnimations = false;

      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              child: ArcaProgressBar(value: 0.25, showPercentage: true),
            ),
          ),
        ),
      );
      expect(find.text('25%'), findsOneWidget);

      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              child: ArcaProgressBar(value: 0.75, showPercentage: true),
            ),
          ),
        ),
      );
      // Immediate snap without waiting for 600ms animation frames.
      expect(find.text('75%'), findsOneWidget);
    });
  });
}
