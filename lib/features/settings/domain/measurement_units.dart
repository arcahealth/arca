import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

/// Preferred unit for body weight measurements.
enum WeightUnit {
  kg('kg', 'Kilograms'),
  lb('lb', 'Pounds');

  const WeightUnit(this.symbol, this.label);

  final String symbol;
  final String label;
}

/// Preferred unit for body temperature measurements.
enum TemperatureUnit {
  celsius('°C', 'Celsius'),
  fahrenheit('°F', 'Fahrenheit');

  const TemperatureUnit(this.symbol, this.label);

  final String symbol;
  final String label;
}

/// Preferred unit for blood glucose measurements.
enum GlucoseUnit {
  mgDl('mg/dL', 'Milligrams per deciliter'),
  mmolL('mmol/L', 'Millimoles per liter');

  const GlucoseUnit(this.symbol, this.label);

  final String symbol;
  final String label;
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
