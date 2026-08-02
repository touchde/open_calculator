/// Renders numeric values in a human friendly way: thousands separators,
/// up to 12 significant digits, and scientific notation for extremes.
class MathFormatter {
  static const int sigDigits = 12;

  static String format(double v) {
    if (v.isNaN) return 'Undefined';
    if (v.isInfinite) return v > 0 ? '\u221e' : '-\u221e';
    if (v == 0) return '0';
    final abs = v.abs();
    if (abs >= 1e15 || abs < 1e-9) {
      return _formatExponential(v);
    }
    return _formatDecimal(v);
  }

  static String _formatDecimal(double v) {
    final abs = v.abs();
    if (v == v.truncateToDouble() && abs <= 1e15) {
      final sign = v < 0 ? '-' : '';
      return '$sign${_group(v.abs().truncate().toString())}';
    }
    var s = v.toStringAsPrecision(sigDigits);
    if (s.contains('e') || s.contains('E')) {
      s = _expandExponential(s);
    }
    final isNeg = s.startsWith('-');
    if (isNeg) s = s.substring(1);

    final parts = s.split('.');
    final intPart = _group(parts[0]);
    var frac = parts.length > 1 ? parts[1] : '';
    frac = frac.replaceAll(RegExp(r'0+$'), '');
    final sign = isNeg ? '-' : '';
    if (frac.isEmpty) return '$sign$intPart';
    return '$sign$intPart.$frac';
  }

  /// Expands a short exponential like `1.00000000000e-9` into a fixed-point
  /// decimal (`0.000000001`) so small magnitudes render naturally.
  static String _expandExponential(String s) {
    final m = RegExp(r'^([+-]?)(\d+)\.?(\d*)e([+-]?\d+)$').firstMatch(s);
    if (m == null) return s;
    final sign = m.group(1)!;
    final digits = m.group(2)! + m.group(3)!;
    final exp = int.parse(m.group(4)!);
    final pointPos = m.group(2)!.length + exp;
    if (pointPos <= 0) {
      return '$sign${'0.${'0' * -pointPos}$digits'}';
    }
    if (pointPos >= digits.length) {
      return '$sign$digits${'0' * (pointPos - digits.length)}';
    }
    return '$sign${digits.substring(0, pointPos)}.${digits.substring(pointPos)}';
  }

  static String _formatExponential(double v) {
    final s = v.toStringAsExponential(sigDigits - 1);
    return _normalizeExponent(s);
  }

  /// Converts `1.234567890120000e+12` into `1.23456789012 \u00d7 10^12`.
  static String _normalizeExponent(String s) {
    final m = RegExp(r'^([+-]?[\d.]+)[eE]([+-]?\d+)$').firstMatch(s);
    if (m == null) return s;
    var mantissa = m.group(1)!;
    var exponent = m.group(2)!;
    final isNeg = mantissa.startsWith('-');
    if (isNeg) mantissa = mantissa.substring(1);

    mantissa = mantissa.replaceAll(RegExp(r'0+$'), '');
    mantissa = mantissa.replaceAll(RegExp(r'\.$'), '');
    if (mantissa.startsWith('.')) mantissa = '0$mantissa';

    var expInt = int.parse(exponent);
    final sign = isNeg ? '-' : '';
    return '$sign$mantissa \u00d7 10^$expInt';
  }

  static String _group(String digits) {
    final sb = StringBuffer();
    var count = 0;
    for (var i = digits.length - 1; i >= 0; i--) {
      sb.write(digits[i]);
      count++;
      if (count % 3 == 0 && i != 0) sb.write(',');
    }
    return sb.toString().split('').reversed.join();
  }
}
