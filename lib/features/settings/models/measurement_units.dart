import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

/// Preferred unit for body weight measurements.
enum WeightUnit(final String symbol, final String label) {
  kg('kg', 'Kilograms'),
  lb('lb', 'Pounds'),
}

/// Preferred unit for body temperature measurements.
enum TemperatureUnit(final String symbol, final String label) {
  celsius('°C', 'Celsius'),
  fahrenheit('°F', 'Fahrenheit'),
}

/// Preferred unit for blood glucose measurements.
enum GlucoseUnit(final String symbol, final String label) {
  mgDl('mg/dL', 'Milligrams per deciliter'),
  mmolL('mmol/L', 'Millimoles per liter'),
}

/// Immutable user preferences for clinical measurement units.
@overrideEquality
final class const MeasurementUnits({
  final WeightUnit weight = .kg,
  final TemperatureUnit temperature = .celsius,
  final GlucoseUnit glucose = .mgDl,
}) {
  MeasurementUnits copyWith({
    WeightUnit? weight,
    TemperatureUnit? temperature,
    GlucoseUnit? glucose,
  }) => MeasurementUnits(
    weight: weight ?? this.weight,
    temperature: temperature ?? this.temperature,
    glucose: glucose ?? this.glucose,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeasurementUnits &&
          weight == other.weight &&
          temperature == other.temperature &&
          glucose == other.glucose;

  @override
  int get hashCode => Object.hash(weight, temperature, glucose);
}
