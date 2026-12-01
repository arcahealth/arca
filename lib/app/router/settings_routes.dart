import 'package:arca/app/router/router.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/settings.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:kaisel/kaisel.dart';

/// Sealed application route hierarchy for the settings module.
sealed class const SettingsRoute() extends KaiselRoute {
  const factory index() = _SettingsIndex;
}

final class const _SettingsIndex() extends SettingsRoute;

/// Self-contained routing module managing the settings flow.
final class const SettingsModule() extends RouteModule<SettingsRoute> {
  @override
  List<SettingsRoute> get initialStack => const [.index()];

  @override
  Widget buildPage(BuildContext context, SettingsRoute route) {
    final kvStore = CircuitProvider.of(context).get<KeyValueStore>();

    return switch (route) {
      _SettingsIndex() => SettingsScreen(
        store: kvStore,
        onBack: () => context.router<ArcaRoute>().pop(),
        onResetSuccess: () => context.router<ArcaRoute>().set([const .onboarding()]),
      ),
    };
  }
}
