import 'dart:ui' as ui;

import 'package:arca_ui/arca_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChromaticBounce, ChromaticEmitter & ArcaSurfaceMaterial', () {
    test('ArcaSurfaceMaterial presets and copyWith preserve values', () {
      const base = ArcaSurfaceMaterial.frostedCeramic;
      final modulated = base.copyWith(reflectivity: 0.35, rimIntensity: 0.70);

      expect(modulated.falloffRadius, base.falloffRadius);
      expect(modulated.bevelWidth, base.bevelWidth);
      expect(modulated.reflectivity, 0.35);
      expect(modulated.rimIntensity, 0.70);
      expect(ArcaSurfaceMaterial.anodizedTint.rimIntensity, greaterThan(base.rimIntensity));
      expect(ArcaSurfaceMaterial.softDiffuser.falloffRadius, greaterThan(base.falloffRadius));
      expect(ArcaSurfaceMaterial.chromeBar.falloffRadius, 44.0);
    });

    testWidgets('ChromaticBounce renders child and adapts to ArcaTheme', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.dark,
            child: Center(
              child: ChromaticBounce(
                material: ArcaSurfaceMaterial.anodizedTint,
                padding: const EdgeInsets.all(ArcaSpacing.md),
                child: const Text('Bounce Surface'),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Bounce Surface'), findsOneWidget);
      expect(find.byType(ChromaticBounce), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ChromaticLightScope updates receivers when emitters move or scroll', (tester) async {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      var lanternLeft = 122.5;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.dark,
            child: StatefulBuilder(
              builder: (context, setState) => ChromaticLightScope(
                child: Column(
                  children: [
                    SizedBox(
                      width: 250.0,
                      height: 250.0,
                      child: ChromaticBounce(
                        child: Stack(
                          children: [
                            Positioned(
                              left: lanternLeft,
                              top: 122.5,
                              child: ChromaticEmitter(
                                color: const Color(0xFFFF7A3D),
                                borderRadius: ArcaRadii.pill,
                                child: const SizedBox(width: 5.0, height: 5.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 100.0,
                      child: ListView.builder(
                        controller: scrollController,
                        scrollDirection: .horizontal,
                        itemCount: 8,
                        itemBuilder: (_, index) => ChromaticEmitter(
                          color: index.isEven ? const Color(0xFF00C2D1) : const Color(0xFF7B61FF),
                          borderRadius: ArcaRadii.md,
                          child: const SizedBox(width: 120.0, height: 80.0),
                        ),
                      ),
                    ),
                    ArcaButton(
                      label: 'Move Lantern',
                      onPressed: () => setState(() => lanternLeft = 16.0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Move Lantern'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      scrollController.jumpTo(140.0);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('ChromaticEmitter encloses inner card and supports standalone ArcaButton bounce', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: ChromaticLightScope(
              child: Column(
                mainAxisSize: .min,
                children: [
                  ChromaticEmitter(
                    color: const Color(0xFF00C2D1),
                    borderRadius: ArcaRadii.lg,
                    isEnclosing: true,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: ArcaCard(
                        child: const Text('Enclosed Card'),
                      ),
                    ),
                  ),
                  const SizedBox(height: ArcaSpacing.md),
                  ArcaButton(
                    label: 'FooBar',
                    variant: .bounce,
                    trailingBadge: true,
                    trailingBadgeColor: const Color(0xFF7B61FF),
                    trailingIcon: const Text('→'),
                    onPressed: () => tapped = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Enclosed Card'), findsOneWidget);
      expect(find.text('FooBar'), findsOneWidget);

      await tester.tap(find.text('FooBar'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shader renders bounded 5px lantern falloff with unlit far corners', (tester) async {
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/chromatic_bounce.frag');
      });

      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.dark,
            child: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: 250.0,
                  height: 250.0,
                  child: ChromaticBounce(
                    material: ArcaSurfaceMaterial.chromeBar.copyWith(
                      falloffRadius: 48.0,
                      reflectivity: 0.5,
                    ),
                    borderRadius: .zero,
                    borderWidth: 0.0,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 122.5,
                          top: 122.5,
                          child: ChromaticEmitter(
                            color: const Color(0xFFFF7A3D),
                            borderRadius: ArcaRadii.pill,
                            child: const SizedBox(width: 5.0, height: 5.0),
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
      );

      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      final image = await tester.runAsync(() async {
        final boundary = boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 1.0);
        final bytes = await img.toByteData(format: .rawRgba);
        img.dispose();
        return bytes;
      });

      expect(image, isNotNull);
      final data = image!;
      int pixelRed(int x, int y) => data.getUint8((y * 250 + x) * 4);

      // Far corner (10, 10) is well outside 48px falloff -> stays at calm dark base (#23 = 35).
      final cornerRed = pixelRed(10, 10);
      // Pixel 14px right of the 5px center lantern -> lit by Amber (#FF7A3D).
      final nearRed = pixelRed(139, 125);

      expect(cornerRed, closeTo(ArcaColorScheme.dark.surfaceElevated.r * 255, 2));
      expect(nearRed, greaterThan(cornerRed + 12));
    });

    testWidgets('shader renders light-mode button right-end bounce and enclosing card rim bounce', (tester) async {
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/chromatic_bounce.frag');
      });

      final buttonBoundaryKey = GlobalKey();
      final cardBoundaryKey = GlobalKey();

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: ChromaticLightScope(
              child: Column(
                mainAxisSize: .min,
                children: [
                  RepaintBoundary(
                    key: buttonBoundaryKey,
                    child: SizedBox(
                      width: 240.0,
                      height: 48.0,
                      child: ChromaticBounce(
                        material: ArcaSurfaceMaterial.chromeBar.copyWith(
                          falloffRadius: 40.0,
                          reflectivity: 0.45,
                        ),
                        borderRadius: ArcaRadii.pill,
                        borderWidth: 0.0,
                        child: Align(
                          alignment: .centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChromaticEmitter(
                              color: const Color(0xFF7B61FF),
                              borderRadius: ArcaRadii.pill,
                              child: const SizedBox(width: 28.0, height: 28.0),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 64.0),
                  ChromaticEmitter(
                    color: const Color(0xFF00C2D1),
                    borderRadius: ArcaRadii.lg,
                    falloffRadius: 48.0,
                    isEnclosing: true,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: RepaintBoundary(
                        key: cardBoundaryKey,
                        child: SizedBox(
                          width: 160.0,
                          height: 120.0,
                          child: ChromaticBounce(
                            material: ArcaSurfaceMaterial.chromeBar.copyWith(
                              falloffRadius: 48.0,
                              reflectivity: 0.45,
                            ),
                            borderRadius: ArcaRadii.md,
                            borderWidth: 0.0,
                            child: const SizedBox.expand(),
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
      );

      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      final buttonBytes = await tester.runAsync(() async {
        final boundary = buttonBoundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 1.0);
        final bytes = await img.toByteData(format: .rawRgba);
        img.dispose();
        return bytes;
      });
      final cardBytes = await tester.runAsync(() async {
        final boundary = cardBoundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 1.0);
        final bytes = await img.toByteData(format: .rawRgba);
        img.dispose();
        return bytes;
      });

      final btn = buttonBytes!;
      (int r, int g, int b) btnPixel(int x, int y) {
        final idx = (y * 240 + x) * 4;
        return (btn.getUint8(idx), btn.getUint8(idx + 1), btn.getUint8(idx + 2));
      }

      // Left side of FooBar button (x = 20, y = 24) stays pure white (#FFFFFF).
      final leftBtn = btnPixel(20, 24);
      expect(leftBtn.$1, 255);
      expect(leftBtn.$2, 255);
      expect(leftBtn.$3, 255);

      // Right side near Indigo badge (x = 196, y = 24) picks up subtle indigo tint (b > g).
      final rightBtn = btnPixel(196, 24);
      expect(rightBtn.$3, greaterThan(rightBtn.$2 + 4));

      final crd = cardBytes!;
      (int r, int g, int b) cardPixel(int x, int y) {
        final idx = (y * 160 + x) * 4;
        return (crd.getUint8(idx), crd.getUint8(idx + 1), crd.getUint8(idx + 2));
      }

      // Outer perimeter of enclosed card (x = 2, y = 60) catches subtle cyan bounce (b > r).
      final cardEdge = cardPixel(2, 60);
      expect(cardEdge.$3, greaterThan(cardEdge.$1 + 6));

      // Center of enclosed card (x = 80, y = 60) stays calm white (#FFFFFF).
      final cardCenter = cardPixel(80, 60);
      expect(cardCenter.$1, 255);
      expect(cardCenter.$2, 255);
      expect(cardCenter.$3, 255);
    });

    testWidgets('shader renders visible light-mode surrounding falloff radius around 5px lantern', (tester) async {
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/chromatic_bounce.frag');
      });

      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: 250.0,
                  height: 250.0,
                  child: ChromaticBounce(
                    material: ArcaSurfaceMaterial.chromeBar,
                    borderRadius: .zero,
                    borderWidth: 0.0,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 122.5,
                          top: 122.5,
                          child: ChromaticEmitter(
                            color: const Color(0xFFFF7A3D),
                            borderRadius: ArcaRadii.pill,
                            child: const SizedBox(width: 5.0, height: 5.0),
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
      );

      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      final bytes = await tester.runAsync(() async {
        final boundary = boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 1.0);
        final data = await img.toByteData(format: .rawRgba);
        img.dispose();
        return data;
      });

      final data = bytes!;
      (int r, int g, int b) pixel(int x, int y) {
        final idx = (y * 250 + x) * 4;
        return (data.getUint8(idx), data.getUint8(idx + 1), data.getUint8(idx + 2));
      }

      // Far corner (10, 10) stays pure white (#FFFFFF).
      expect(pixel(10, 10), (255, 255, 255));

      // Mid-radius (20 px from center, well inside 44 px falloff) shows clear warm bounce (r > b + 10).
      final midRadius = pixel(145, 125);
      expect(midRadius.$1, greaterThan(midRadius.$3 + 10));
    });

    testWidgets('child emitter does not bleed out of its host ChromaticBounce into enclosing card', (tester) async {
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/chromatic_bounce.frag');
      });

      final outerBoundaryKey = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: ChromaticLightScope(
              child: Center(
                child: RepaintBoundary(
                  key: outerBoundaryKey,
                  child: SizedBox(
                    width: 220.0,
                    height: 120.0,
                    child: ChromaticBounce(
                      material: ArcaSurfaceMaterial.chromeBar.copyWith(falloffRadius: 60.0),
                      borderRadius: .zero,
                      borderWidth: 0.0,
                      child: Align(
                        alignment: .centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: SizedBox(
                            width: 120.0,
                            height: 48.0,
                            child: ChromaticBounce(
                              material: ArcaSurfaceMaterial.chromeBar.copyWith(falloffRadius: 60.0),
                              borderRadius: ArcaRadii.pill,
                              borderWidth: 0.0,
                              child: Align(
                                alignment: .centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: ChromaticEmitter(
                                    color: const Color(0xFFFF7A3D),
                                    borderRadius: ArcaRadii.pill,
                                    child: const SizedBox(width: 28.0, height: 28.0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      final bytes = await tester.runAsync(() async {
        final boundary = outerBoundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 1.0);
        final data = await img.toByteData(format: .rawRgba);
        img.dispose();
        return data;
      });

      final data = bytes!;
      (int r, int g, int b) pixel(int x, int y) {
        final idx = (y * 220 + x) * 4;
        return (data.getUint8(idx), data.getUint8(idx + 1), data.getUint8(idx + 2));
      }

      // Outer card pixel 12 px to the right of the inner button (x = 148, y = 60)
      // must remain pure white (#FFFFFF) with zero orange bleed from the button.
      expect(pixel(148, 60), (255, 255, 255));

      // Inside the inner button right next to the emitter (x = 100, y = 60) is warmly lit.
      final insideButton = pixel(100, 60);
      expect(insideButton.$1, greaterThan(insideButton.$3 + 10));
    });

    testWidgets('ChromaticBounceMode contained, fallthrough, and combined behave and converge as specified', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/chromatic_bounce.frag');
      });

      Future<(int r, int g, int b)> sampleAt(ChromaticBounceMode mode, int x, int y) async {
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: ArcaTheme(
              colors: ArcaColorScheme.light,
              child: ChromaticLightScope(
                child: Center(
                  child: ChromaticEmitter(
                    color: const Color(0xFF0066FF),
                    borderRadius: ArcaRadii.lg,
                    falloffRadius: 48.0,
                    isEnclosing: true,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: RepaintBoundary(
                        key: boundaryKey,
                        child: SizedBox(
                          width: 160.0,
                          height: 120.0,
                          child: ChromaticBounce(
                            mode: mode,
                            material: ArcaSurfaceMaterial.chromeBar.copyWith(
                              falloffRadius: 48.0,
                              reflectivity: 0.50,
                              rimIntensity: 0.70,
                            ),
                            borderRadius: ArcaRadii.md,
                            borderWidth: 0.0,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 10.0,
                                  top: 50.0,
                                  child: ChromaticEmitter(
                                    color: const Color(0xFFFF2A2A),
                                    borderRadius: ArcaRadii.pill,
                                    child: const SizedBox(width: 20.0, height: 20.0),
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
            ),
          ),
        );

        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pump();

        final bytes = await tester.runAsync(() async {
          final boundary = boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await boundary.toImage(pixelRatio: 1.0);
          final data = await img.toByteData(format: .rawRgba);
          img.dispose();
          return data;
        });

        final data = bytes!;
        final idx = (y * 160 + x) * 4;
        return (data.getUint8(idx), data.getUint8(idx + 1), data.getUint8(idx + 2));
      }

      // 1. Contained: outer blue does not enter right edge; inner red lights left side.
      expect(await sampleAt(.contained, 158, 60), (255, 255, 255));
      final containedLeft = await sampleAt(.contained, 20, 60);
      expect(containedLeft.$1, greaterThan(containedLeft.$3 + 10));

      // 2. Fallthrough: outer blue bleeds through right edge; inner red is ignored.
      final fallthroughRight = await sampleAt(.fallthrough, 158, 60);
      expect(fallthroughRight.$3, greaterThan(fallthroughRight.$1 + 10));
      final fallthroughLeft = await sampleAt(.fallthrough, 20, 60);
      expect(fallthroughLeft.$3, greaterThanOrEqualTo(fallthroughLeft.$1));

      // 3. Combined: outer blue and inner red blend in linear light into purple/magenta where they overlap.
      final combinedRight = await sampleAt(.combined, 158, 60);
      expect(combinedRight.$3, greaterThan(combinedRight.$1 + 10));
      final combinedInner = await sampleAt(.combined, 32, 60);
      expect(combinedInner.$1, greaterThan(combinedInner.$3 + 8));
      final converged = await sampleAt(.combined, 3, 60);
      expect(converged.$1, greaterThan(converged.$2 + 8));
      expect(converged.$3, greaterThan(converged.$2 + 8));
    });

    testWidgets('ChromaticBounceTheme propagates subtree defaults and supports per-widget overrides', (tester) async {
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/chromatic_bounce.frag');
      });

      final disabledKey = GlobalKey();
      final overriddenKey = GlobalKey();

      await tester.pumpWidget(
        Directionality(
          textDirection: .ltr,
          child: ArcaTheme(
            colors: ArcaColorScheme.light,
            child: ChromaticLightScope(
              child: ChromaticBounceTheme(
                enabled: false,
                mode: .fallthrough,
                material: ArcaSurfaceMaterial.softDiffuser,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    RepaintBoundary(
                      key: disabledKey,
                      child: SizedBox(
                        width: 100.0,
                        height: 60.0,
                        child: ChromaticBounce(
                          borderRadius: .zero,
                          child: Align(
                            alignment: .center,
                            child: ChromaticEmitter(
                              color: const Color(0xFFFF2A2A),
                              borderRadius: ArcaRadii.pill,
                              child: const SizedBox(width: 20.0, height: 20.0),
                            ),
                          ),
                        ),
                      ),
                    ),
                    RepaintBoundary(
                      key: overriddenKey,
                      child: SizedBox(
                        width: 100.0,
                        height: 60.0,
                        child: ChromaticBounce(
                          enabled: true,
                          mode: .contained,
                          borderRadius: .zero,
                          child: Align(
                            alignment: .center,
                            child: ChromaticEmitter(
                              color: const Color(0xFFFF2A2A),
                              borderRadius: ArcaRadii.pill,
                              child: const SizedBox(width: 20.0, height: 20.0),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ArcaHeader(
                      title: 'Header',
                      material: ArcaSurfaceMaterial.frostedCeramic,
                      bounceMode: .fallthrough,
                    ),
                    ArcaStepper(
                      value: 1,
                      onChanged: (_) {},
                      material: ArcaSurfaceMaterial.anodizedTint,
                      bounceMode: .contained,
                    ),
                    ArcaSegmentedControl<String>(
                      selectedValue: 'a',
                      onChanged: (_) {},
                      material: ArcaSurfaceMaterial.interactivePill,
                      bounceMode: .combined,
                      segments: const [
                        ArcaSegment(value: 'a', label: 'A'),
                        ArcaSegment(value: 'b', label: 'B'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      Future<(int r, int g, int b)> sampleBoundary(GlobalKey key, int x, int y) async {
        final bytes = await tester.runAsync(() async {
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await boundary.toImage(pixelRatio: 1.0);
          final data = await img.toByteData(format: .rawRgba);
          img.dispose();
          return data;
        });
        final idx = (y * 100 + x) * 4;
        return (bytes!.getUint8(idx), bytes.getUint8(idx + 1), bytes.getUint8(idx + 2));
      }

      // Theme has enabled: false -> surface remains flat white even next to emitter.
      expect(await sampleBoundary(disabledKey, 30, 30), (255, 255, 255));

      // Local override enabled: true, mode: .contained -> surface renders red bounce.
      final overridden = await sampleBoundary(overriddenKey, 30, 30);
      expect(overridden.$1, greaterThan(overridden.$3 + 10));
    });
  });
}
