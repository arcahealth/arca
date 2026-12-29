import 'package:arca/core/storage/storage.dart';
import 'package:arca/features/settings/models/measurement_units.dart';
import 'package:arca/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Baremetal settings screen wired to [SettingsCubit].
final class const SettingsScreen({
  required final KeyValueStorage store,
  super.key,
  final VoidCallback? onBack,
  final VoidCallback? onResetSuccess,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsCubit(store)..load(),
      child: _SettingsView(
        onBack: onBack,
        onResetSuccess: onResetSuccess,
      ),
    );
  }
}

final class const _SettingsView({
  final VoidCallback? onBack,
  final VoidCallback? onResetSuccess,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              if (onBack case final back?) _Tap(label: 'Back', semanticsLabel: 'Go back', onTap: back),
              const Text('Settings'),
            ],
          ),
          Expanded(
            child: BlocConsumer<SettingsCubit, SettingsState>(
              listener: (context, state) {
                if (kDebugMode && state is SettingsResetSuccess) {
                  onResetSuccess?.call();
                }
              },
              builder: (context, state) => switch (state) {
                SettingsLoading() => const Center(child: Text('Loading settings...')),
                SettingsFailure(:final message) => Column(
                  children: [
                    Text(message),
                    _Tap(
                      label: 'Retry',
                      semanticsLabel: 'Retry loading settings',
                      onTap: () => context.read<SettingsCubit>().load(),
                    ),
                  ],
                ),
                SettingsLoaded(:final units, :final appVersion, :final isResetting, :final errorMessage) =>
                  _SettingsBody(
                    units: units,
                    appVersion: appVersion,
                    isResetting: isResetting,
                    errorMessage: errorMessage,
                  ),
                SettingsResetSuccess(:final units, :final appVersion) => _SettingsBody(
                  units: units,
                  appVersion: appVersion,
                  isResetting: true,
                  errorMessage: null,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class const _SettingsBody({
  required final MeasurementUnits units,
  required final String appVersion,
  required final bool isResetting,
  required final String? errorMessage,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const Text('MEASUREMENT UNITS'),
          _UnitRow<WeightUnit>(
            title: 'Weight',
            options: WeightUnit.values,
            selected: units.weight,
            labelFor: (u) => u.symbol,
            semanticsLabelFor: (u) => 'Weight unit ${u.label} (${u.symbol})',
            onSelected: cubit.setWeightUnit,
          ),
          _UnitRow<TemperatureUnit>(
            title: 'Temperature',
            options: TemperatureUnit.values,
            selected: units.temperature,
            labelFor: (u) => u.symbol,
            semanticsLabelFor: (u) => 'Temperature unit ${u.label} (${u.symbol})',
            onSelected: cubit.setTemperatureUnit,
          ),
          _UnitRow<GlucoseUnit>(
            title: 'Glucose',
            options: GlucoseUnit.values,
            selected: units.glucose,
            labelFor: (u) => u.symbol,
            semanticsLabelFor: (u) => 'Glucose unit ${u.label} (${u.symbol})',
            onSelected: cubit.setGlucoseUnit,
          ),
          const Text('PRIVACY & STORAGE'),
          const Text('100% On-Device'),
          Text(appVersion),
          if (errorMessage case final message?) Text(message),
          if (kDebugMode)
            _Tap(
              label: 'Reset Onboarding',
              semanticsLabel: 'Reset onboarding and return to welcome screen',
              onTap: isResetting ? null : cubit.resetOnboarding,
            ),
        ],
      ),
    );
  }
}

final class const _UnitRow<T>({
  required final String title,
  required final List<T> options,
  required final T selected,
  required final String Function(T) labelFor,
  required final String Function(T) semanticsLabelFor,
  required final ValueChanged<T> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title)),
        for (final option in options)
          Expanded(
            child: _Tap(
              label: labelFor(option),
              semanticsLabel: semanticsLabelFor(option),
              selected: option == selected,
              onTap: () => onSelected(option),
            ),
          ),
      ],
    );
  }
}

final class const _Tap({
  required final String label,
  required final String semanticsLabel,
  final bool? selected,
  final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: onTap != null,
    label: semanticsLabel,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: .opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(child: Text(label)),
      ),
    ),
  );
}
