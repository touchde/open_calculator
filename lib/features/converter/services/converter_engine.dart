import '../../../core/math/math_error.dart';
import '../../../core/math/math_formatter.dart';
import '../models/unit.dart';

/// Performs conversions between units (including affine ones like °F).
class ConverterEngine {
  const ConverterEngine();

  double convert(double value, Unit from, Unit to) {
    if (from.category != to.category) {
      throw const MathException(MathErrorType.invalidArgument, 'Incompatible units');
    }
    if (from.offset != 0 || to.offset != 0) {
      final base = from.toBase(value);
      return to.fromBase(base);
    }
    return value * from.factor / to.factor;
  }

  /// Formats a converted value; falls back to exponential for extremes.
  String formatResult(double v) {
    if (v.isNaN) return 'Undefined';
    if (v.isInfinite) return v > 0 ? '∞' : '-∞';
    if (v == 0) return '0';
    if (v.abs() >= 1e15 || v.abs() <= 1e-9) {
      return MathFormatter.format(v);
    }
    var s = v.toStringAsPrecision(12);
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return _groupDecimal(s);
  }

  String _groupDecimal(String s) {
    final isNeg = s.startsWith('-');
    if (isNeg) s = s.substring(1);
    final parts = s.split('.');
    var intPart = parts[0];
    final sb = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) sb.write(',');
      sb.write(intPart[i]);
    }
    intPart = sb.toString();
    final sign = isNeg ? '-' : '';
    if (parts.length == 1) return '$sign$intPart';
    return '$sign$intPart.${parts[1]}';
  }
}
