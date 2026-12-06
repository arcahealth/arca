import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';
import 'chromatic_bounce.dart';

/// Soft-modern bottom sheet surface for clinical details, selectors, and confirmations.
///
/// Adapts to [ArcaTheme.of(context)], applies [ChromaticBounce] ambient
/// radiosity, and wraps its content in a bottom-only [SafeArea].
class const ArcaBottomSheet({
  required final Widget child,
  super.key,
  final String? title,
  final String? subtitle,
  final Widget? trailing,
  final bool showDragHandle = true,
  final ArcaSurfaceMaterial? material,
  final ChromaticBounceMode? bounceMode,
  final EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(
    ArcaSpacing.lg,
    ArcaSpacing.sm,
    ArcaSpacing.lg,
    ArcaSpacing.lg,
  ),
  final String? semanticsLabel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = ArcaTheme.of(context);
    final hasHeader = title != null || subtitle != null || trailing != null;

    return Semantics(
      container: true,
      label: semanticsLabel ?? title,
      child: ChromaticBounce(
        material: material,
        mode: bounceMode,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ArcaRadii.rawLg),
        ),
        baseColor: colors.surface,
        borderWidth: 0.0,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                if (showDragHandle)
                  Padding(
                    padding: const EdgeInsets.only(bottom: ArcaSpacing.md),
                    child: Center(
                      child: SizedBox(
                        width: 36.0,
                        height: 4.0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.border,
                            borderRadius: ArcaRadii.pill,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (hasHeader) ...[
                  Row(
                    crossAxisAlignment: .start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          mainAxisSize: .min,
                          children: [
                            if (title != null)
                              Text(
                                title!,
                                style: ArcaTypography.title.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                            if (subtitle != null) ...[
                              const SizedBox(height: ArcaSpacing.xxs),
                              Text(
                                subtitle!,
                                style: ArcaTypography.bodyMedium.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: ArcaSpacing.sm),
                        trailing!,
                      ],
                    ],
                  ),
                  const SizedBox(height: ArcaSpacing.md),
                ],
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents an [ArcaBottomSheet] as a modal overlay route using pure `widgets.dart`.
Future<T?> showArcaBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  Widget? trailing,
  bool showDragHandle = true,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = false,
  ArcaSurfaceMaterial? material,
  ChromaticBounceMode? bounceMode,
  String? semanticsLabel,
}) {
  final colors = ArcaTheme.of(context);
  final resolvedMaterial = material ?? ChromaticBounceTheme.maybeOf(context)?.material;
  final resolvedBounceMode = bounceMode ?? ChromaticBounceTheme.maybeOf(context)?.mode;
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _ArcaBottomSheetRoute<T>(
      colors: colors,
      builder: builder,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      showDragHandle: showDragHandle,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      material: resolvedMaterial,
      bounceMode: resolvedBounceMode,
      semanticsLabel: semanticsLabel,
    ),
  );
}

class _ArcaBottomSheetRoute<T> extends PopupRoute<T> {
  _ArcaBottomSheetRoute({
    required this.colors,
    required this.builder,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.showDragHandle,
    required this.isDismissible,
    required this.enableDrag,
    required this.material,
    required this.bounceMode,
    required this.semanticsLabel,
  });

  final ArcaColorScheme colors;
  final WidgetBuilder builder;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final bool showDragHandle;
  final bool isDismissible;
  final bool enableDrag;
  final ArcaSurfaceMaterial? material;
  final ChromaticBounceMode? bounceMode;
  final String? semanticsLabel;

  @override
  Color? get barrierColor => colors.brightness == .dark ? const Color(0x99000000) : const Color(0x66000000);

  @override
  bool get barrierDismissible => isDismissible;

  @override
  String? get barrierLabel => semanticsLabel ?? title ?? 'Dismiss sheet';

  @override
  Duration get transitionDuration => ArcaUIControls.resolveDuration(const Duration(milliseconds: 240));

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    return ArcaTheme(
      colors: colors,
      child: ChromaticLightScope(
        child: Align(
          alignment: .bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: _SheetDragDismissWrapper(
              enabled: enableDrag && isDismissible,
              onDismiss: () => Navigator.of(context).maybePop(),
              child: ArcaBottomSheet(
                title: title,
                subtitle: subtitle,
                trailing: trailing,
                showDragHandle: showDragHandle,
                material: material,
                bounceMode: bounceMode,
                semanticsLabel: semanticsLabel,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!ArcaUIControls.motionsEnabled) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.0, 1.0),
        end: Offset.zero,
      ).animate(curved),
      child: child,
    );
  }
}

class _SheetDragDismissWrapper extends StatefulWidget {
  const _SheetDragDismissWrapper({
    required this.enabled,
    required this.onDismiss,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_SheetDragDismissWrapper> createState() => _SheetDragDismissWrapperState();
}

class _SheetDragDismissWrapperState extends State<_SheetDragDismissWrapper> {
  double _dragOffset = 0.0;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return GestureDetector(
      behavior: .translucent,
      onVerticalDragUpdate: (details) {
        final next = _dragOffset + details.delta.dy;
        setState(() => _dragOffset = next < 0.0 ? 0.0 : next);
      },
      onVerticalDragEnd: (details) {
        if (_dragOffset > 96.0 || details.velocity.pixelsPerSecond.dy > 500.0) {
          widget.onDismiss();
        } else {
          setState(() => _dragOffset = 0.0);
        }
      },
      onVerticalDragCancel: () => setState(() => _dragOffset = 0.0),
      child: Transform.translate(
        offset: Offset(0.0, _dragOffset),
        child: widget.child,
      ),
    );
  }
}
