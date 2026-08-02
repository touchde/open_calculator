import 'dart:math' as math;

import '../../../core/math/math_error.dart';
import '../models/programmer_enums.dart';

/// Pure functions implementing programmer-style arithmetic, bitwise logic,
/// base conversion and two's complement masking. Everything works on [BigInt]
/// so 64-bit words are represented exactly.
class ProgrammerEngine {
  ProgrammerEngine._();

  static const String hexDigits = '0123456789ABCDEF';

  /// Word mask, e.g. `0xFF` for 8-bit words.
  static BigInt wordMask(WordSize size) => (BigInt.one << size.bits) - BigInt.one;

  /// Truncates an arbitrary integer to the given word size (unsigned).
  static BigInt toUnsigned(BigInt v, WordSize size) => v & wordMask(size);

  /// Interprets a masked value as a signed two's complement integer.
  static BigInt toSigned(BigInt v, WordSize size) {
    final unsigned = toUnsigned(v, size);
    final signBit = BigInt.one << (size.bits - 1);
    return unsigned >= signBit ? unsigned - (BigInt.one << size.bits) : unsigned;
  }

  /// Parses text in the given base (may carry a leading `-`).
  static BigInt parse(String text, ProgrammerBase base) {
    final clean = text.trim().replaceAll('_', '').replaceAll(' ', '').toUpperCase();
    if (clean.isEmpty) return BigInt.zero;
    if (clean == '-' || clean == '+') {
      throw const MathException(MathErrorType.syntax, 'Invalid number');
    }
    try {
      return BigInt.parse(clean, radix: base.radix);
    } catch (_) {
      throw MathException(MathErrorType.syntax, 'Invalid digit for $base');
    }
  }

  /// Formats [value] for the given base / word size / signedness.
  static String format(
    BigInt value, {
    required ProgrammerBase base,
    required WordSize size,
    required bool signed,
  }) {
    if (base == ProgrammerBase.dec) {
      final v = signed ? toSigned(value, size) : toUnsigned(value, size);
      return v.toString();
    }
    final unsigned = toUnsigned(value, size);
    return unsigned.toRadixString(base.radix).toUpperCase();
  }

  /// Applies a binary operation. Results are masked back into the word.
  static BigInt applyBinary(BigInt a, BigInt b, ProgOpType op, WordSize size) {
    if (op == ProgOpType.not) {
      throw const MathException(MathErrorType.invalidArgument, 'NOT is unary');
    }
    switch (op) {
      case ProgOpType.add:
        return toUnsigned(a + b, size);
      case ProgOpType.sub:
        return toUnsigned(a - b, size);
      case ProgOpType.mul:
        return toUnsigned(a * b, size);
      case ProgOpType.div:
        if (b == BigInt.zero) {
          throw const MathException(MathErrorType.divideByZero);
        }
        return toUnsigned(a ~/ b, size);
      case ProgOpType.mod:
        if (b == BigInt.zero) {
          throw const MathException(MathErrorType.divideByZero);
        }
        return toUnsigned(a % b, size);
      case ProgOpType.and:
        return a & b;
      case ProgOpType.or:
        return a | b;
      case ProgOpType.xor:
        return a ^ b;
      case ProgOpType.nand:
        return ~(a & b) & wordMask(size);
      case ProgOpType.nor:
        return ~(a | b) & wordMask(size);
      case ProgOpType.xnor:
        return ~(a ^ b) & wordMask(size);
      case ProgOpType.shl:
        final shift = _shiftCount(b);
        if (shift >= size.bits) return BigInt.zero;
        return toUnsigned(a << shift, size);
      case ProgOpType.shr:
        final shift = _shiftCount(b);
        if (shift >= size.bits) return BigInt.zero;
        return toUnsigned(a, size) >> shift;
      case ProgOpType.sar:
        final shift = _shiftCount(b);
        final signed = toSigned(a, size);
        if (shift >= size.bits) {
          return signed.isNegative ? wordMask(size) : BigInt.zero;
        }
        return toUnsigned(signed >> shift, size);
      case ProgOpType.rol:
        return _rotate(a, b, size, left: true);
      case ProgOpType.ror:
        return _rotate(a, b, size, left: false);
      case ProgOpType.not:
        return ~a & wordMask(size);
    }
  }

  /// Applies the unary NOT operation.
  static BigInt applyUnary(BigInt a, WordSize size) => ~a & wordMask(size);

  static BigInt _rotate(BigInt a, BigInt b, WordSize size, {required bool left}) {
    final bits = size.bits;
    if (bits == 0) return BigInt.zero;
    final unsigned = toUnsigned(a, size);
    final shift = _shiftCount(b) % bits;
    if (shift == 0) return unsigned;
    return left
        ? toUnsigned((unsigned << shift) | (unsigned >> (bits - shift)), size)
        : toUnsigned((unsigned >> shift) | (unsigned << (bits - shift)), size);
  }

  static int _shiftCount(BigInt b) {
    final n = b.toInt();
    if (n < 0) throw const MathException(MathErrorType.range, 'Negative shift');
    return n;
  }

  /// Number of digits needed to display the value in the given base.
  static int digitCount(BigInt value, ProgrammerBase base, WordSize size) {
    final unsigned = toUnsigned(value, size);
    if (unsigned == BigInt.zero) return 1;
    return math.max(1, unsigned.toRadixString(base.radix).length);
  }
}
