import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/core/math/math_formatter.dart';

void main() {
  group('MathFormatter', () {
    test('zero and small integers', () {
      expect(MathFormatter.format(0), '0');
      expect(MathFormatter.format(-0.0), '0');
      expect(MathFormatter.format(5), '5');
      expect(MathFormatter.format(-5), '-5');
    });

    test('thousands grouping', () {
      expect(MathFormatter.format(1234), '1,234');
      expect(MathFormatter.format(1234567), '1,234,567');
      expect(MathFormatter.format(1234567.891), '1,234,567.891');
      expect(MathFormatter.format(999999999999), '999,999,999,999');
      expect(MathFormatter.format(999999999999999), '999,999,999,999,999');
    });

    test('decimal precision', () {
      expect(MathFormatter.format(0.1 + 0.2), '0.3');
      expect(MathFormatter.format(1 / 3), '0.333333333333');
      expect(MathFormatter.format(3.14159265358979), '3.14159265359');
      expect(MathFormatter.format(2.718281828459045), '2.71828182846');
      expect(MathFormatter.format(-1234.5), '-1,234.5');
      expect(MathFormatter.format(0.5), '0.5');
      expect(MathFormatter.format(0.000000001), '0.000000001');
    });

    test('scientific notation', () {
      expect(MathFormatter.format(1e15), '1 \u00d7 10^15');
      expect(MathFormatter.format(-1e15), '-1 \u00d7 10^15');
      expect(MathFormatter.format(1e-10), '1 \u00d7 10^-10');
      expect(MathFormatter.format(2.5e20), '2.5 \u00d7 10^20');
      expect(MathFormatter.format(100.0), '100');
      expect(MathFormatter.format(1e-100), '1 \u00d7 10^-100');
    });

    test('infinities and nan', () {
      expect(MathFormatter.format(double.infinity), '\u221e');
      expect(MathFormatter.format(double.negativeInfinity), '-\u221e');
      expect(MathFormatter.format(double.nan), 'Undefined');
    });

    test('exact float artifacts removed', () {
      expect(MathFormatter.format(0.30000000000000004), '0.3');
      expect(MathFormatter.format(2.1999999999999999), '2.2');
    });
  });
}
