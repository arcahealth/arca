import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

const int _kMaxEmitters = 8;

/// Controls how [ChromaticBounce] collects and mixes light across container
/// boundaries.
enum ChromaticBounceMode {
  /// Luminance from internal child emitters stays contained inside the
  /// container, radiating outward up to the container boundary or `falloffRadius`.
  contained,

  /// Luminance from external surrounding, sibling, or enclosing emitters
  /// bleeds inward across container boundaries from outside to inside.
  fallthrough,

  /// Combines [contained] and [fallthrough]: internal light radiates outward
  /// while external light falls through from outside, converging smoothly
  /// into a mixed color where they meet.
  combined,
}

/// Subtree defaults for [ChromaticBounce] surfaces across a screen or section.
///
/// Allows an app or screen to tune [material], [mode], or disable radiosity
/// ([enabled]) for a subtree while still allowing individual widgets to
/// override any property locally.
class ChromaticBounceTheme extends InheritedWidget {
  const ChromaticBounceTheme({
    required super.child,
    super.key,
    this.material,
    this.mode,
    this.enabled = true,
  });

  final ArcaSurfaceMaterial? material;
  final ChromaticBounceMode? mode;
  final bool enabled;

  /// Returns the nearest [ChromaticBounceTheme] ancestor, or `null` if none.
  static ChromaticBounceTheme? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChromaticBounceTheme>();

  @override
  bool updateShouldNotify(ChromaticBounceTheme oldWidget) =>
      material != oldWidget.material || mode != oldWidget.mode || enabled != oldWidget.enabled;
}

/// Scopes [ChromaticEmitter] light sources to descendant [ChromaticBounce]
/// surfaces without triggering widget rebuilds when emitters move or scroll.
///
/// Wrap a screen, section, or overlay in [ChromaticLightScope] to isolate
/// which emitters contribute light to surfaces inside that subtree.
class const ChromaticLightScope({
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  @override
  State<ChromaticLightScope> createState() => _ChromaticLightScopeState();

  static _ChromaticLightRegistry? _maybeRegistryOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ChromaticLightScopeInherited>()?.registry;
}

class _ChromaticLightScopeState extends State<ChromaticLightScope> {
  final _ChromaticLightRegistry _registry = _ChromaticLightRegistry();

  @override
  void dispose() {
    _registry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (_) {
        _registry.notifyReceivers();
        return false;
      },
      child: _ChromaticLightScopeInherited(
        registry: _registry,
        child: widget.child,
      ),
    );
  }
}

class _ChromaticLightScopeInherited extends InheritedWidget {
  const _ChromaticLightScopeInherited({
    required this.registry,
    required super.child,
  });

  final _ChromaticLightRegistry registry;

  @override
  bool updateShouldNotify(_ChromaticLightScopeInherited oldWidget) => registry != oldWidget.registry;
}

class _ChromaticLightRegistry {
  final Set<_RenderChromaticEmitter> _emitters = <_RenderChromaticEmitter>{};
  final Set<_RenderChromaticBounce> _receivers = <_RenderChromaticBounce>{};
  bool _postFrameScheduled = false;
  bool _disposed = false;

  Iterable<_RenderChromaticEmitter> get emitters => _emitters;

  void registerEmitter(_RenderChromaticEmitter emitter) {
    _emitters.add(emitter);
    notifyReceivers();
  }

  void unregisterEmitter(_RenderChromaticEmitter emitter) {
    _emitters.remove(emitter);
    notifyReceivers();
  }

  void registerReceiver(_RenderChromaticBounce receiver) {
    _receivers.add(receiver);
  }

  void unregisterReceiver(_RenderChromaticBounce receiver) {
    _receivers.remove(receiver);
  }

  void notifyReceivers() {
    if (_disposed || _receivers.isEmpty) return;

    var needsDeferredNotify = false;
    for (final receiver in _receivers) {
      if (!receiver.attached) continue;
      final owner = receiver.owner;
      if (owner == null) continue;
      if (owner.debugDoingPaint) {
        needsDeferredNotify = true;
      } else {
        receiver.markNeedsPaint();
      }
    }

    if (needsDeferredNotify) {
      schedulePostFrameNotify();
    }
  }

  void schedulePostFrameNotify() {
    if (_disposed || _postFrameScheduled || _receivers.isEmpty) return;
    _postFrameScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _postFrameScheduled = false;
      notifyReceivers();
    });
  }

  void dispose() {
    _disposed = true;
    _emitters.clear();
    _receivers.clear();
  }
}

/// Marks a colored widget as a physical lantern emitter inside the nearest
/// [ChromaticLightScope].
///
/// The child paints untouched; its global bounds, corner radius, [color],
/// [falloffRadius], and [intensity] are read directly by nearby
/// [ChromaticBounce] surfaces during paint with zero widget rebuilds.
class const ChromaticEmitter({
  required final Color color,
  required final Widget child,
  super.key,
  final Color? secondaryColor,
  final BorderRadiusGeometry borderRadius = .zero,
  final double? falloffRadius,
  final double intensity = 1.0,
  final bool isEnclosing = false,
  final bool enabled = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final directionality = Directionality.maybeOf(context) ?? .ltr;
    final resolvedRadius = borderRadius.resolve(directionality);
    return _ChromaticEmitterRenderWidget(
      registry: ChromaticLightScope._maybeRegistryOf(context),
      color: color,
      secondaryColor: secondaryColor ?? color,
      cornerRadius: resolvedRadius.topLeft.x,
      falloffRadius: falloffRadius,
      intensity: intensity,
      isEnclosing: isEnclosing,
      enabled: enabled,
      child: child,
    );
  }
}

class _ChromaticEmitterRenderWidget extends SingleChildRenderObjectWidget {
  const _ChromaticEmitterRenderWidget({
    required this.registry,
    required this.color,
    required this.secondaryColor,
    required this.cornerRadius,
    required this.falloffRadius,
    required this.intensity,
    required this.isEnclosing,
    required this.enabled,
    required super.child,
  });

  final _ChromaticLightRegistry? registry;
  final Color color;
  final Color secondaryColor;
  final double cornerRadius;
  final double? falloffRadius;
  final double intensity;
  final bool isEnclosing;
  final bool enabled;

  @override
  _RenderChromaticEmitter createRenderObject(BuildContext context) => _RenderChromaticEmitter(
    registry,
    color,
    secondaryColor,
    cornerRadius,
    falloffRadius,
    intensity,
    isEnclosing,
    enabled,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderChromaticEmitter renderObject) {
    renderObject.updateConfig(
      registry: registry,
      color: color,
      secondaryColor: secondaryColor,
      cornerRadius: cornerRadius,
      falloffRadius: falloffRadius,
      intensity: intensity,
      isEnclosing: isEnclosing,
      enabled: enabled,
    );
  }
}

class _RenderChromaticEmitter extends RenderProxyBox {
  _RenderChromaticEmitter(
    this._registry,
    this.color,
    this.secondaryColor,
    this.cornerRadius,
    this.falloffRadius,
    this.intensity,
    this.isEnclosing,
    this.enabled,
  );

  _ChromaticLightRegistry? _registry;
  Color color;
  Color secondaryColor;
  double cornerRadius;
  double? falloffRadius;
  double intensity;
  bool isEnclosing;
  bool enabled;

  Offset? _lastPaintedOrigin;
  Size? _lastPaintedSize;

  void updateConfig({
    required _ChromaticLightRegistry? registry,
    required Color color,
    required Color secondaryColor,
    required double cornerRadius,
    required double? falloffRadius,
    required double intensity,
    required bool isEnclosing,
    required bool enabled,
  }) {
    final registryChanged = _registry != registry;
    if (registryChanged) {
      if (attached) {
        _registry?.unregisterEmitter(this);
      }
      _registry = registry;
      if (attached) {
        _registry?.registerEmitter(this);
      }
    }

    final configChanged =
        this.color != color ||
        this.secondaryColor != secondaryColor ||
        this.cornerRadius != cornerRadius ||
        this.falloffRadius != falloffRadius ||
        this.intensity != intensity ||
        this.isEnclosing != isEnclosing ||
        this.enabled != enabled;

    if (configChanged) {
      this.color = color;
      this.secondaryColor = secondaryColor;
      this.cornerRadius = cornerRadius;
      this.falloffRadius = falloffRadius;
      this.intensity = intensity;
      this.isEnclosing = isEnclosing;
      this.enabled = enabled;
      if (!registryChanged) {
        _registry?.notifyReceivers();
      }
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _registry?.registerEmitter(this);
  }

  @override
  void detach() {
    _registry?.unregisterEmitter(this);
    _lastPaintedOrigin = null;
    _lastPaintedSize = null;
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    _registry?.notifyReceivers();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (!attached || !hasSize) return;
    final currentOrigin = localToGlobal(Offset.zero);
    if (_lastPaintedOrigin != null && (_lastPaintedOrigin != currentOrigin || _lastPaintedSize != size)) {
      _registry?.schedulePostFrameNotify();
    }
    _lastPaintedOrigin = currentOrigin;
    _lastPaintedSize = size;
  }
}

/// Ambient radiosity & chromatic bounce surface powered by `chromatic_bounce.frag`.
///
/// Renders analytical linear-light radiosity from nearby [ChromaticEmitter]
/// sources (child badges, neighboring items, scrolling cards, or enclosing
/// containers) directly via a [ui.FragmentShader] `Paint` pass with smooth
/// bounded falloff and zero pixelation or geometric distortion.
class const ChromaticBounce({
  required final Widget child,
  super.key,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? mode,
  final bool? enabled,
  final BorderRadiusGeometry borderRadius = ArcaRadii.lg,
  final EdgeInsetsGeometry? padding,
  final Color? baseColor,
  final Color? borderColor,
  final double borderWidth = 0.0,
  final double? falloffRadius,
  final double? reflectivity,
  final double? rimIntensity,
  final double? bevelWidth,
}) extends StatefulWidget {
  @override
  State<ChromaticBounce> createState() => _ChromaticBounceState();
}

class _ChromaticBounceState extends State<ChromaticBounce> {
  static Future<ui.FragmentProgram?>? _programFuture;
  static ui.FragmentProgram? _cachedProgram;

  final _ChromaticLightRegistry _localRegistry = _ChromaticLightRegistry();
  ui.FragmentProgram? _program = _cachedProgram;

  @override
  void initState() {
    super.initState();
    if (_program == null) {
      _loadProgram();
    }
  }

  @override
  void dispose() {
    _localRegistry.dispose();
    super.dispose();
  }

  Future<void> _loadProgram() async {
    _programFuture ??= _resolveFragmentProgram();

    final loaded = await _programFuture;
    if (mounted && loaded != null && _program != loaded) {
      setState(() => _program = loaded);
    }
  }

  static Future<ui.FragmentProgram?> _resolveFragmentProgram() async {
    for (final assetKey in const [
      'packages/arca_ui/shaders/chromatic_bounce.frag',
      'shaders/chromatic_bounce.frag',
    ]) {
      try {
        final program = await ui.FragmentProgram.fromAsset(assetKey);
        return _cachedProgram = program;
      } catch (_) {
        // Try package-local key when running tests inside packages/arca_ui.
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final bounceTheme = ChromaticBounceTheme.maybeOf(context);
    final effectiveEnabled = widget.enabled ?? bounceTheme?.enabled ?? true;
    final resolvedMaterial = widget.material ?? bounceTheme?.material ?? ArcaSurfaceMaterial.chromeBar;
    final effectiveMode = widget.mode ?? bounceTheme?.mode ?? .combined;
    final effectiveMaterial = resolvedMaterial.copyWith(
      falloffRadius: widget.falloffRadius,
      reflectivity: widget.reflectivity,
      rimIntensity: widget.rimIntensity,
      bevelWidth: widget.bevelWidth,
      baseTint: widget.baseColor,
    );
    final effectiveBase = effectiveMaterial.resolveBaseTint(colors);
    final isDark = colors.brightness == .dark;
    final effectiveBorder = widget.borderColor ?? colors.textPrimary.withValues(alpha: isDark ? 0.14 : 0.08);
    final resolvedRadius = widget.borderRadius.resolve(Directionality.of(context));

    final innerChild = widget.padding != null ? Padding(padding: widget.padding!, child: widget.child) : widget.child;

    final outerRegistry = ChromaticLightScope._maybeRegistryOf(context);

    return ClipRRect(
      borderRadius: resolvedRadius,
      child: DecoratedBox(
        position: .foreground,
        decoration: BoxDecoration(
          borderRadius: resolvedRadius,
          border: widget.borderWidth > 0.0
              ? Border.all(
                  color: effectiveBorder,
                  width: widget.borderWidth,
                )
              : null,
        ),
        child: _ChromaticBounceRenderWidget(
          outerRegistry: outerRegistry,
          localRegistry: _localRegistry,
          program: effectiveEnabled ? _program : null,
          material: effectiveMaterial,
          mode: effectiveMode,
          baseColor: effectiveBase,
          borderRadius: resolvedRadius,
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) {
              _localRegistry.notifyReceivers();
              return false;
            },
            child: _ChromaticLightScopeInherited(
              registry: _localRegistry,
              child: innerChild,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChromaticBounceRenderWidget extends SingleChildRenderObjectWidget {
  const _ChromaticBounceRenderWidget({
    required this.outerRegistry,
    required this.localRegistry,
    required this.program,
    required this.material,
    required this.mode,
    required this.baseColor,
    required this.borderRadius,
    required super.child,
  });

  final _ChromaticLightRegistry? outerRegistry;
  final _ChromaticLightRegistry localRegistry;
  final ui.FragmentProgram? program;
  final ArcaSurfaceMaterial material;
  final ChromaticBounceMode mode;
  final Color baseColor;
  final BorderRadius borderRadius;

  @override
  _RenderChromaticBounce createRenderObject(BuildContext context) => _RenderChromaticBounce(
    outerRegistry,
    localRegistry,
    program,
    material,
    mode,
    baseColor,
    borderRadius,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderChromaticBounce renderObject) {
    renderObject
      ..outerRegistry = outerRegistry
      ..localRegistry = localRegistry
      ..program = program
      ..material = material
      ..mode = mode
      ..baseColor = baseColor
      ..borderRadius = borderRadius;
  }
}

class const _EmitterSample({
  required final Rect rect,
  required final double cornerRadius,
  required final double falloffRadius,
  required final double intensity,
  required final double mode,
  required final Color color,
  required final Color secondaryColor,
  required final double boxDistance,
  required final double area,
});

class _RenderChromaticBounce extends RenderProxyBox {
  _RenderChromaticBounce(
    this._outerRegistry,
    this._localRegistry,
    this._program,
    this._material,
    this._mode,
    this._baseColor,
    this._borderRadius,
  );

  _ChromaticLightRegistry? _outerRegistry;
  _ChromaticLightRegistry _localRegistry;
  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  ArcaSurfaceMaterial _material;
  ChromaticBounceMode _mode;
  Color _baseColor;
  BorderRadius _borderRadius;

  set outerRegistry(_ChromaticLightRegistry? value) {
    if (_outerRegistry == value) return;
    if (attached) {
      _outerRegistry?.unregisterReceiver(this);
    }
    _outerRegistry = value;
    if (attached) {
      _outerRegistry?.registerReceiver(this);
    }
    markNeedsPaint();
  }

  set localRegistry(_ChromaticLightRegistry value) {
    if (_localRegistry == value) return;
    if (attached) {
      _localRegistry.unregisterReceiver(this);
    }
    _localRegistry = value;
    if (attached) {
      _localRegistry.registerReceiver(this);
    }
    markNeedsPaint();
  }

  set program(ui.FragmentProgram? value) {
    if (_program == value) return;
    _program = value;
    _shader?.dispose();
    _shader = null;
    markNeedsPaint();
  }

  set material(ArcaSurfaceMaterial value) {
    if (_material == value) return;
    _material = value;
    markNeedsPaint();
  }

  set mode(ChromaticBounceMode value) {
    if (_mode == value) return;
    _mode = value;
    markNeedsPaint();
  }

  set baseColor(Color value) {
    if (_baseColor == value) return;
    _baseColor = value;
    markNeedsPaint();
  }

  set borderRadius(BorderRadius value) {
    if (_borderRadius == value) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _outerRegistry?.registerReceiver(this);
    _localRegistry.registerReceiver(this);
  }

  @override
  void detach() {
    _outerRegistry?.unregisterReceiver(this);
    _localRegistry.unregisterReceiver(this);
    super.detach();
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }

  List<_EmitterSample> _collectActiveEmitters() {
    final outerEmitters = _outerRegistry?.emitters ?? const <_RenderChromaticEmitter>[];
    final localEmitters = _localRegistry.emitters;
    if (outerEmitters.isEmpty && localEmitters.isEmpty) {
      return const <_EmitterSample>[];
    }

    final selfRect = Offset.zero & size;
    final samples = <_EmitterSample>[];

    void collectFrom(Iterable<_RenderChromaticEmitter> emitters) {
      for (final emitter in emitters) {
        if (!emitter.enabled || emitter.intensity <= 0.0 || emitter.color.a <= 0.0) {
          continue;
        }
        if (!emitter.attached || emitter.owner != owner || !emitter.hasSize || emitter.size.isEmpty) {
          continue;
        }

        final transform = emitter.getTransformTo(this);
        final localRect = MatrixUtils.transformRect(transform, Offset.zero & emitter.size);
        final reach = emitter.falloffRadius ?? _material.falloffRadius;

        final dx = localRect.left > selfRect.right
            ? localRect.left - selfRect.right
            : (selfRect.left > localRect.right ? selfRect.left - localRect.right : 0.0);
        final dy = localRect.top > selfRect.bottom
            ? localRect.top - selfRect.bottom
            : (selfRect.top > localRect.bottom ? selfRect.top - localRect.bottom : 0.0);
        final boxDistance = math.sqrt(dx * dx + dy * dy);
        if (boxDistance > reach) {
          continue;
        }

        final enclosesReceiver =
            emitter.isEnclosing &&
            localRect.left <= selfRect.left + 1.0 &&
            localRect.top <= selfRect.top + 1.0 &&
            localRect.right >= selfRect.right - 1.0 &&
            localRect.bottom >= selfRect.bottom - 1.0;

        samples.add(
          _EmitterSample(
            rect: localRect,
            cornerRadius: emitter.cornerRadius,
            falloffRadius: emitter.falloffRadius ?? 0.0,
            intensity: emitter.intensity,
            mode: enclosesReceiver ? 1.0 : 0.0,
            color: emitter.color,
            secondaryColor: emitter.secondaryColor,
            boxDistance: boxDistance,
            area: localRect.width * localRect.height,
          ),
        );
      }
    }

    switch (_mode) {
      case .contained:
        collectFrom(localEmitters);
      case .fallthrough:
        collectFrom(outerEmitters);
      case .combined:
        collectFrom(outerEmitters);
        collectFrom(localEmitters);
    }

    if (samples.length > _kMaxEmitters) {
      samples.sort((a, b) {
        final distCompare = a.boxDistance.compareTo(b.boxDistance);
        if (distCompare != 0) return distCompare;
        return a.area.compareTo(b.area);
      });
    }

    return samples;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;

    final rrect = _borderRadius.toRRect(Offset.zero & size);
    final program = _program;
    if (program == null) {
      context.canvas.drawRRect(rrect.shift(offset), Paint()..color = _baseColor);
      super.paint(context, offset);
      return;
    }

    final shader = _shader ??= program.fragmentShader();
    final emitters = _collectActiveEmitters();
    final activeCount = math.min(emitters.length, _kMaxEmitters);

    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, _borderRadius.topLeft.x)
      ..setFloat(3, _baseColor.r)
      ..setFloat(4, _baseColor.g)
      ..setFloat(5, _baseColor.b)
      ..setFloat(6, _baseColor.a)
      ..setFloat(7, _material.reflectivity)
      ..setFloat(8, _material.rimIntensity)
      ..setFloat(9, _material.bevelWidth)
      ..setFloat(10, _material.falloffRadius)
      ..setFloat(11, activeCount.toDouble());

    for (var i = 0; i < activeCount; i++) {
      final emitter = emitters[i];
      final rectBase = 12 + i * 4;
      final metaBase = 44 + i * 4;
      final colorBase = 76 + i * 4;
      final colorEndBase = 108 + i * 4;

      shader
        ..setFloat(rectBase, emitter.rect.center.dx)
        ..setFloat(rectBase + 1, emitter.rect.center.dy)
        ..setFloat(rectBase + 2, emitter.rect.width * 0.5)
        ..setFloat(rectBase + 3, emitter.rect.height * 0.5)
        ..setFloat(metaBase, emitter.cornerRadius)
        ..setFloat(metaBase + 1, emitter.falloffRadius)
        ..setFloat(metaBase + 2, emitter.intensity)
        ..setFloat(metaBase + 3, emitter.mode)
        ..setFloat(colorBase, emitter.color.r)
        ..setFloat(colorBase + 1, emitter.color.g)
        ..setFloat(colorBase + 2, emitter.color.b)
        ..setFloat(colorBase + 3, emitter.color.a)
        ..setFloat(colorEndBase, emitter.secondaryColor.r)
        ..setFloat(colorEndBase + 1, emitter.secondaryColor.g)
        ..setFloat(colorEndBase + 2, emitter.secondaryColor.b)
        ..setFloat(colorEndBase + 3, emitter.secondaryColor.a);
    }

    context.canvas.save();
    context.canvas.translate(offset.dx, offset.dy);
    context.canvas.drawRRect(rrect, Paint()..shader = shader);
    context.canvas.restore();

    super.paint(context, offset);
  }
}
