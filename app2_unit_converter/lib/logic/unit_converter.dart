/// Pure conversion logic for the Smart Unit & CGPA Calculator.
///
/// Keeping the maths separate from the widgets makes it easy to unit test.
library;

enum UnitCategory { temperature, length, weight }

extension UnitCategoryLabel on UnitCategory {
  String get label => switch (this) {
        UnitCategory.temperature => 'Temperature',
        UnitCategory.length => 'Length',
        UnitCategory.weight => 'Weight',
      };
}

class UnitOption {
  const UnitOption({
    required this.id,
    required this.name,
    required this.symbol,
    this.factor = 1,
  });

  final String id;
  final String name;
  final String symbol;

  /// Multiplier used to convert this unit to the category's base unit
  /// (metre for length, kilogram for weight). Unused for temperature.
  final double factor;

  String get label => '$name ($symbol)';
}

const Map<UnitCategory, List<UnitOption>> unitOptions = {
  UnitCategory.temperature: [
    UnitOption(id: 'c', name: 'Celsius', symbol: '°C'),
    UnitOption(id: 'f', name: 'Fahrenheit', symbol: '°F'),
    UnitOption(id: 'k', name: 'Kelvin', symbol: 'K'),
  ],
  UnitCategory.length: [
    UnitOption(id: 'm', name: 'Meter', symbol: 'm', factor: 1),
    UnitOption(id: 'ft', name: 'Foot', symbol: 'ft', factor: 0.3048),
    UnitOption(id: 'cm', name: 'Centimeter', symbol: 'cm', factor: 0.01),
    UnitOption(id: 'km', name: 'Kilometer', symbol: 'km', factor: 1000),
    UnitOption(id: 'mi', name: 'Mile', symbol: 'mi', factor: 1609.344),
    UnitOption(id: 'in', name: 'Inch', symbol: 'in', factor: 0.0254),
  ],
  UnitCategory.weight: [
    UnitOption(id: 'kg', name: 'Kilogram', symbol: 'kg', factor: 1),
    UnitOption(id: 'lb', name: 'Pound', symbol: 'lb', factor: 0.45359237),
    UnitOption(id: 'g', name: 'Gram', symbol: 'g', factor: 0.001),
    UnitOption(id: 'oz', name: 'Ounce', symbol: 'oz', factor: 0.028349523125),
  ],
};

UnitOption unitById(UnitCategory category, String id) {
  return unitOptions[category]!.firstWhere((unit) => unit.id == id);
}

double _temperatureToCelsius(double value, String fromId) {
  return switch (fromId) {
    'c' => value,
    'f' => (value - 32) * 5 / 9,
    'k' => value - 273.15,
    _ => throw ArgumentError('Unknown temperature unit: $fromId'),
  };
}

double _temperatureFromCelsius(double celsius, String toId) {
  return switch (toId) {
    'c' => celsius,
    'f' => celsius * 9 / 5 + 32,
    'k' => celsius + 273.15,
    _ => throw ArgumentError('Unknown temperature unit: $toId'),
  };
}

/// Returns an error message when a temperature is below absolute zero.
String? temperatureValidationError(
  double value,
  UnitCategory category,
  String fromId,
) {
  if (category != UnitCategory.temperature) return null;
  final celsius = _temperatureToCelsius(value, fromId);
  if (celsius < -273.15 - 1e-9) {
    return 'Temperature cannot be below absolute zero.';
  }
  return null;
}

double convertUnit({
  required double value,
  required UnitCategory category,
  required String fromId,
  required String toId,
}) {
  if (category == UnitCategory.temperature) {
    return _temperatureFromCelsius(
      _temperatureToCelsius(value, fromId),
      toId,
    );
  }
  final from = unitById(category, fromId);
  final to = unitById(category, toId);
  return value * from.factor / to.factor;
}

/// Formats a double for display without noisy trailing zeros.
String formatNumber(double value, {int maxDecimals = 4}) {
  if (value.isNaN || value.isInfinite) return '-';
  if (value == 0) return '0';

  final absValue = value.abs();
  if (absValue >= 1e12) {
    final exponential = value.toStringAsExponential(4);
    final parts = exponential.split('e');
    var mantissa = parts[0];
    if (mantissa.contains('.')) {
      mantissa = mantissa.replaceFirst(RegExp(r'0+$'), '');
      if (mantissa.endsWith('.')) {
        mantissa = mantissa.substring(0, mantissa.length - 1);
      }
    }
    return '${mantissa}e${parts[1]}';
  }

  var text = value.toStringAsFixed(maxDecimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
  }
  if (text == '-0') return '0';
  return text;
}
