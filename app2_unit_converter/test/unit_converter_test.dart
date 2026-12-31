import 'package:flutter_test/flutter_test.dart';

import 'package:app2_unit_converter/logic/unit_converter.dart';

void main() {
  group('temperature conversions', () {
    test('0 Celsius equals 32 Fahrenheit', () {
      final result = convertUnit(
        value: 0,
        category: UnitCategory.temperature,
        fromId: 'c',
        toId: 'f',
      );
      expect(result, closeTo(32, 0.0001));
    });

    test('100 Celsius equals 212 Fahrenheit and 373.15 Kelvin', () {
      expect(
        convertUnit(
          value: 100,
          category: UnitCategory.temperature,
          fromId: 'c',
          toId: 'f',
        ),
        closeTo(212, 0.0001),
      );
      expect(
        convertUnit(
          value: 100,
          category: UnitCategory.temperature,
          fromId: 'c',
          toId: 'k',
        ),
        closeTo(373.15, 0.0001),
      );
    });

    test('32 Fahrenheit equals 0 Celsius', () {
      final result = convertUnit(
        value: 32,
        category: UnitCategory.temperature,
        fromId: 'f',
        toId: 'c',
      );
      expect(result, closeTo(0, 0.0001));
    });

    test('below absolute zero is rejected', () {
      expect(
        temperatureValidationError(-5, UnitCategory.temperature, 'k'),
        isNotNull,
      );
      expect(
        temperatureValidationError(-300, UnitCategory.temperature, 'c'),
        isNotNull,
      );
      expect(
        temperatureValidationError(0, UnitCategory.temperature, 'c'),
        isNull,
      );
    });
  });

  group('length conversions', () {
    test('1 metre equals 3.280839895 feet', () {
      final result = convertUnit(
        value: 1,
        category: UnitCategory.length,
        fromId: 'm',
        toId: 'ft',
      );
      expect(result, closeTo(3.280839895, 0.00001));
    });

    test('1 kilometre equals 100000 centimetres and 1000 metres', () {
      expect(
        convertUnit(
          value: 1,
          category: UnitCategory.length,
          fromId: 'km',
          toId: 'cm',
        ),
        closeTo(100000, 0.0001),
      );
      expect(
        convertUnit(
          value: 1,
          category: UnitCategory.length,
          fromId: 'km',
          toId: 'm',
        ),
        closeTo(1000, 0.0001),
      );
    });

    test('12 inches equals 1 foot', () {
      final result = convertUnit(
        value: 12,
        category: UnitCategory.length,
        fromId: 'in',
        toId: 'ft',
      );
      expect(result, closeTo(1, 0.0001));
    });
  });

  group('weight conversions', () {
    test('1 kilogram equals 2.2046226218 pounds', () {
      final result = convertUnit(
        value: 1,
        category: UnitCategory.weight,
        fromId: 'kg',
        toId: 'lb',
      );
      expect(result, closeTo(2.2046226218, 0.00001));
    });

    test('1000 grams equals 1 kilogram', () {
      final result = convertUnit(
        value: 1000,
        category: UnitCategory.weight,
        fromId: 'g',
        toId: 'kg',
      );
      expect(result, closeTo(1, 0.0001));
    });

    test('same unit returns the original value', () {
      final result = convertUnit(
        value: 42.5,
        category: UnitCategory.weight,
        fromId: 'kg',
        toId: 'kg',
      );
      expect(result, closeTo(42.5, 0.0001));
    });
  });

  group('formatNumber', () {
    test('removes trailing zeros but keeps whole numbers intact', () {
      expect(formatNumber(100), '100');
      expect(formatNumber(33.80000), '33.8');
      expect(formatNumber(0), '0');
      expect(formatNumber(-0.0000001), '0');
    });

    test('rounds to a sensible number of decimals', () {
      expect(formatNumber(3.280839895), '3.2808');
    });
  });
}
