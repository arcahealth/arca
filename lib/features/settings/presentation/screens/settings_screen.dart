import 'package:arca_ui/arca_ui.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:arca/core/widgets/widgets.dart';
import 'package:arca/features/settings/models/measurement_units.dart';
import 'package:arca/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Settings v1 screen for measurement units, on-device privacy status, and debug onboarding reset.
///
/// Mounts [SettingsCubit] at the top of the settings widget tree and communicates
/// navigation intent via [onBack] and [onResetSuccess].
final class const SettingsScreen({
  required final KeyValueStore store,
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
    return ArcaScaffold(
      header: ArcaHeader(
        title: 'Settings',
        subtitle: 'Preferences & Privacy',
        leading: NullableBuilder(
          onBack,
          builder: (context, back) => ArcaButton(
            label: 'Back',
            leadingIcon: const PhosphorIcon(
              PhosphorIconsBold.arrowLeft,
              size: 18,
            ),
            variant: .secondary,
            semanticsLabel: 'Go back',
            onPressed: back,
          ),
        ),
      ),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (kDebugMode && state is SettingsResetSuccess) {
            onResetSuccess?.call();
          }
        },
        builder: (context, state) => switch (state) {
          SettingsLoading() => const Center(
            child: Text('Loading settings...', style: ArcaTypography.bodyMedium),
          ),
          SettingsFailure(:final message) => _SettingsErrorView(
            message: message,
            onRetry: () => context.read<SettingsCubit>().load(),
          ),
          SettingsLoaded(
            :final units,
            :final appVersion,
            :final isResetting,
            :final errorMessage,
          ) =>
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
      padding: const EdgeInsets.symmetric(
        horizontal: ArcaSpacing.lg,
        vertical: ArcaSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const Text('MEASUREMENT UNITS', style: ArcaTypography.label),
          const SizedBox(height: ArcaSpacing.sm),
          ArcaCard(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                _UnitPreferenceRow<WeightUnit>(
                  title: 'Weight',
                  options: WeightUnit.values,
                  selected: units.weight,
                  labelFor: (u) => u.symbol,
                  semanticsLabelFor: (u) => 'Weight unit ${u.label} (${u.symbol})',
                  onSelected: cubit.setWeightUnit,
                ),
                const ArcaDivider(
                  margin: EdgeInsets.symmetric(vertical: ArcaSpacing.md),
                ),
                _UnitPreferenceRow<TemperatureUnit>(
                  title: 'Temperature',
                  options: TemperatureUnit.values,
                  selected: units.temperature,
                  labelFor: (u) => u.symbol,
                  semanticsLabelFor: (u) => 'Temperature unit ${u.label} (${u.symbol})',
                  onSelected: cubit.setTemperatureUnit,
                ),
                const ArcaDivider(
                  margin: EdgeInsets.symmetric(vertical: ArcaSpacing.md),
                ),
                _UnitPreferenceRow<GlucoseUnit>(
                  title: 'Glucose',
                  options: GlucoseUnit.values,
                  selected: units.glucose,
                  labelFor: (u) => u.symbol,
                  semanticsLabelFor: (u) => 'Glucose unit ${u.label} (${u.symbol})',
                  onSelected: cubit.setGlucoseUnit,
                ),
              ],
            ),
          ),
          const SizedBox(height: ArcaSpacing.xl),
          const Text('PRIVACY & STORAGE', style: ArcaTypography.label),
          const SizedBox(height: ArcaSpacing.sm),
          ArcaCard(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                const Row(
                  children: [
                    PhosphorIcon(
                      PhosphorIconsBold.shieldCheck,
                      size: 20,
                      color: ArcaColors.success,
                    ),
                    SizedBox(width: ArcaSpacing.xs),
                    Expanded(
                      child: Text(
                        '100% On-Device',
                        style: ArcaTypography.titleMedium,
                      ),
                    ),
                    ArcaBadge(
                      label: 'LOCAL ONLY',
                      variant: .normal,
                    ),
                  ],
                ),
                const SizedBox(height: ArcaSpacing.xs),
                const Text(
                  'All clinical records and preferences are stored locally on your device with zero cloud transmission.',
                  style: ArcaTypography.bodyMedium,
                ),
                const ArcaDivider(
                  margin: EdgeInsets.symmetric(vertical: ArcaSpacing.md),
                ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    const Text('App Version', style: ArcaTypography.bodyLarge),
                    Text(
                      appVersion,
                      style: ArcaTypography.bodyMedium.copyWith(
                        color: ArcaColors.textPrimary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: ArcaSpacing.md),
            ArcaCard(
              borderColor: ArcaColors.danger,
              backgroundColor: ArcaColors.dangerSubtle,
              child: Text(
                errorMessage!,
                style: ArcaTypography.bodyMedium.copyWith(
                  color: ArcaColors.textPrimary,
                ),
              ),
            ),
          ],
          if (kDebugMode) ...[
            const SizedBox(height: ArcaSpacing.lg),
            ArcaButton(
              label: 'Reset Onboarding',
              leadingIcon: const PhosphorIcon(
                PhosphorIconsBold.arrowCounterClockwise,
                size: 18,
              ),
              variant: .secondary,
              isLoading: isResetting,
              semanticsLabel: 'Reset onboarding and return to welcome screen',
              onPressed: isResetting ? null : cubit.resetOnboarding,
            ),
          ],
        ],
      ),
    );
  }
}

final class const _UnitPreferenceRow<T>({
  required final String title,
  required final List<T> options,
  required final T selected,
  required final String Function(T) labelFor,
  required final String Function(T) semanticsLabelFor,
  required final ValueChanged<T> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text(title, style: ArcaTypography.bodyLarge),
        const SizedBox(height: ArcaSpacing.xs),
        Row(
          spacing: ArcaSpacing.xs,
          children: [
            for (final option in options)
              Expanded(
                child: _UnitOptionChip(
                  label: labelFor(option),
                  semanticsLabel: semanticsLabelFor(option),
                  isSelected: option == selected,
                  onTap: () => onSelected(option),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

final class const _UnitOptionChip({
  required final String label,
  required final String semanticsLabel,
  required final bool isSelected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: .opaque,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 48.0,
            minWidth: 48.0,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: ArcaSpacing.md,
            vertical: ArcaSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? ArcaColors.primary : ArcaColors.surfaceElevated,
            borderRadius: ArcaRadii.none,
            border: Border.all(
              color: isSelected ? ArcaColors.primary : ArcaColors.borderSubtle,
              width: 1.0,
            ),
          ),
          alignment: .center,
          child: Text(
            label,
            style: ArcaTypography.button.copyWith(
              color: isSelected ? ArcaColors.textInverse : ArcaColors.textPrimary,
            ),
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ),
      ),
    );
  }
}

final class const _SettingsErrorView({
  required final String message,
  required final VoidCallback onRetry,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(ArcaSpacing.lg),
      child: Center(
        child: ArcaCard(
          borderColor: ArcaColors.danger,
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              const Text('Unable to load settings', style: ArcaTypography.titleMedium),
              const SizedBox(height: ArcaSpacing.xs),
              Text(message, style: ArcaTypography.bodyMedium),
              const SizedBox(height: ArcaSpacing.md),
              ArcaButton(
                label: 'Retry',
                variant: .primary,
                semanticsLabel: 'Retry loading settings',
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Settings Screen',
  group: 'Settings',
  size: PreviewSizes.phone,
)
Widget previewSettingsScreen() => Directionality(
  textDirection: .ltr,
  child: SettingsScreen(
    store: _PreviewKeyValueStore(),
    onBack: () {},
    onResetSuccess: () {},
  ),
);

final class _PreviewKeyValueStore implements KeyValueStore {
  final Map<String, Object> _data = {};

  @override
  Stream<StorageChange> get changes => const Stream.empty();

  @override
  Future<void> clear(Iterable<StorageKey<Object>> keys) async {
    for (final key in keys) {
      _data.remove(key.key);
    }
  }

  @override
  Future<void> close() async {}

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async => _data[key.key] as T?;

  @override
  Future<void> remove(StorageKey<Object> key) async => _data.remove(key.key);

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async => _data[key.key] = value;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => const Stream.empty();
}
