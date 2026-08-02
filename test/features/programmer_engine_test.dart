import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/core/math/math_error.dart';
import 'package:open_calculator/features/programmer/models/programmer_enums.dart';
import 'package:open_calculator/features/programmer/services/programmer_engine.dart';

void main() {
  group('parse / format / base conversion', () {
    test('parses digits in base', () {
      expect(ProgrammerEngine.parse('FF', ProgrammerBase.hex), BigInt.from(255));
      expect(ProgrammerEngine.parse('17', ProgrammerBase.oct), BigInt.from(15));
      expect(ProgrammerEngine.parse('1010', ProgrammerBase.bin), BigInt.from(10));
      expect(ProgrammerEngine.parse('42', ProgrammerBase.dec), BigInt.from(42));
      expect(ProgrammerEngine.parse('-1', ProgrammerBase.dec), BigInt.from(-1));
      expect(ProgrammerEngine.parse('A', ProgrammerBase.hex), BigInt.from(10));
    });

    test('rejects invalid digits', () {
      expect(() => ProgrammerEngine.parse('FF', ProgrammerBase.dec),
          throwsA(isA<MathException>()));
      expect(() => ProgrammerEngine.parse('9', ProgrammerBase.oct),
          throwsA(isA<MathException>()));
      expect(() => ProgrammerEngine.parse('2', ProgrammerBase.bin),
          throwsA(isA<MathException>()));
    });

    test('formats across bases', () {
      final v = BigInt.from(255);
      expect(ProgrammerEngine.format(v, base: ProgrammerBase.hex, size: WordSize.s32, signed: false), 'FF');
      expect(ProgrammerEngine.format(v, base: ProgrammerBase.dec, size: WordSize.s32, signed: false), '255');
      expect(ProgrammerEngine.format(v, base: ProgrammerBase.bin, size: WordSize.s8, signed: false), '11111111');
      expect(ProgrammerEngine.format(v, base: ProgrammerBase.oct, size: WordSize.s16, signed: false), '377');
    });

    test('signed two-complement formatting', () {
      expect(ProgrammerEngine.format(BigInt.from(-1), base: ProgrammerBase.dec, size: WordSize.s8, signed: true), '-1');
      expect(ProgrammerEngine.format(BigInt.from(-1), base: ProgrammerBase.hex, size: WordSize.s8, signed: false), 'FF');
      expect(ProgrammerEngine.format(BigInt.from(-128), base: ProgrammerBase.dec, size: WordSize.s8, signed: true), '-128');
      expect(ProgrammerEngine.format(BigInt.from(-128), base: ProgrammerBase.hex, size: WordSize.s8, signed: false), '80');
    });

    test('unsigned interpretation', () {
      expect(ProgrammerEngine.format(BigInt.from(300), base: ProgrammerBase.dec, size: WordSize.s8, signed: false), '44');
      expect(ProgrammerEngine.format(BigInt.from(300), base: ProgrammerBase.dec, size: WordSize.s8, signed: true), '44');
    });

    test('masking to word size', () {
      expect(ProgrammerEngine.toUnsigned(BigInt.from(300), WordSize.s8), BigInt.from(44));
      expect(ProgrammerEngine.toSigned(ProgrammerEngine.toUnsigned(BigInt.from(-1), WordSize.s8), WordSize.s8), BigInt.from(-1));
      expect(ProgrammerEngine.toSigned(BigInt.from(255), WordSize.s8), BigInt.from(-1));
      expect(ProgrammerEngine.toUnsigned(BigInt.parse('1FFFFFFFFFFFFFFFF', radix: 16), WordSize.s64),
          BigInt.parse('FFFFFFFFFFFFFFFF', radix: 16));
    });

    test('64-bit extremes', () {
      final maxU64 = BigInt.parse('FFFFFFFFFFFFFFFF', radix: 16);
      expect(ProgrammerEngine.format(maxU64, base: ProgrammerBase.hex, size: WordSize.s64, signed: false), 'FFFFFFFFFFFFFFFF');
      expect(ProgrammerEngine.format(maxU64, base: ProgrammerBase.dec, size: WordSize.s64, signed: true), '-1');
    });
  });

  group('arithmetic ops', () {
    BigInt f(String s) => BigInt.parse(s);
    final s64 = WordSize.s64;

    test('add / sub / mul with masking', () {
      expect(ProgrammerEngine.applyBinary(f('255'), f('1'), ProgOpType.add, WordSize.s8), f('0'));
      expect(ProgrammerEngine.applyBinary(f('10'), f('5'), ProgOpType.sub, WordSize.s8), f('5'));
      expect(ProgrammerEngine.applyBinary(f('6'), f('7'), ProgOpType.mul, WordSize.s8), f('42'));
      expect(ProgrammerEngine.applyBinary(BigInt.parse('FFFFFFFFFFFFFFFF', radix: 16), f('1'), ProgOpType.add, s64), f('0'));
    });

    test('division truncates toward zero (result masked to word)', () {
      expect(ProgrammerEngine.applyBinary(f('7'), f('2'), ProgOpType.div, WordSize.s8), f('3'));
      expect(ProgrammerEngine.applyBinary(f('-7'), f('2'), ProgOpType.div, WordSize.s8), f('253'));
      expect(ProgrammerEngine.toSigned(
          ProgrammerEngine.applyBinary(f('-7'), f('2'), ProgOpType.div, WordSize.s8), WordSize.s8),
          f('-3'));
    });

    test('mod uses Dart Euclidean remainder', () {
      expect(ProgrammerEngine.applyBinary(f('7'), f('2'), ProgOpType.mod, WordSize.s8), f('1'));
      expect(ProgrammerEngine.applyBinary(f('-7'), f('2'), ProgOpType.mod, WordSize.s8), f('1'));
      expect(ProgrammerEngine.applyBinary(f('7'), f('-2'), ProgOpType.mod, WordSize.s8), f('1'));
    });

    test('division by zero throws', () {
      expect(() => ProgrammerEngine.applyBinary(f('1'), f('0'), ProgOpType.div, WordSize.s8),
          throwsA(isA<MathException>()));
      expect(() => ProgrammerEngine.applyBinary(f('1'), f('0'), ProgOpType.mod, WordSize.s8),
          throwsA(isA<MathException>()));
    });
  });

  group('bitwise ops', () {
    BigInt f(String s) => BigInt.parse(s);
    final s8 = WordSize.s8;

    test('and / or / xor', () {
      expect(ProgrammerEngine.applyBinary(f('12'), f('10'), ProgOpType.and, s8), f('8'));
      expect(ProgrammerEngine.applyBinary(f('12'), f('10'), ProgOpType.or, s8), f('14'));
      expect(ProgrammerEngine.applyBinary(f('12'), f('10'), ProgOpType.xor, s8), f('6'));
    });

    test('nand / nor / xnor', () {
      expect(ProgrammerEngine.applyBinary(f('12'), f('10'), ProgOpType.nand, s8), f('247'));
      expect(ProgrammerEngine.applyBinary(f('12'), f('10'), ProgOpType.nor, s8), f('241'));
      expect(ProgrammerEngine.applyBinary(f('12'), f('10'), ProgOpType.xnor, s8), f('249'));
    });

    test('not (unary)', () {
      expect(ProgrammerEngine.applyUnary(f('0'), WordSize.s8), f('255'));
      expect(ProgrammerEngine.applyUnary(f('0'), WordSize.s32), f('4294967295'));
      expect(ProgrammerEngine.applyUnary(f('0'), WordSize.s64), BigInt.parse('FFFFFFFFFFFFFFFF', radix: 16));
    });

    test('shifts', () {
      expect(ProgrammerEngine.applyBinary(f('1'), f('4'), ProgOpType.shl, s8), f('16'));
      expect(ProgrammerEngine.applyBinary(f('128'), f('4'), ProgOpType.shr, s8), f('8'));
      expect(ProgrammerEngine.applyBinary(f('1'), f('9'), ProgOpType.shl, s8), f('0'));
    });

    test('arithmetic shift sign extends', () {
      expect(ProgrammerEngine.applyBinary(f('128'), f('4'), ProgOpType.sar, s8), f('248'));
      expect(ProgrammerEngine.applyBinary(f('64'), f('3'), ProgOpType.sar, s8), f('8'));
      expect(ProgrammerEngine.applyBinary(f('128'), f('10'), ProgOpType.sar, s8), f('255'));
    });

    test('rotations', () {
      expect(ProgrammerEngine.applyBinary(f('129'), f('1'), ProgOpType.rol, s8), f('3'));
      expect(ProgrammerEngine.applyBinary(f('129'), f('1'), ProgOpType.ror, s8), f('192'));
      expect(ProgrammerEngine.applyBinary(f('1'), f('7'), ProgOpType.rol, s8), f('128'));
    });

    test('negative shift throws', () {
      expect(() => ProgrammerEngine.applyBinary(f('1'), f('-1'), ProgOpType.shl, s8),
          throwsA(isA<MathException>()));
    });
  });

  group('programmer enums', () {
    test('digit validity', () {
      expect(ProgrammerBase.hex.isDigitValid('A'), isTrue);
      expect(ProgrammerBase.hex.isDigitValid('F'), isTrue);
      expect(ProgrammerBase.dec.isDigitValid('A'), isFalse);
      expect(ProgrammerBase.oct.isDigitValid('7'), isTrue);
      expect(ProgrammerBase.oct.isDigitValid('8'), isFalse);
      expect(ProgrammerBase.bin.isDigitValid('1'), isTrue);
    });

    test('radix values', () {
      expect(ProgrammerBase.dec.radix, 10);
      expect(ProgrammerBase.hex.radix, 16);
      expect(ProgrammerBase.oct.radix, 8);
      expect(ProgrammerBase.bin.radix, 2);
    });

    test('word size bits', () {
      expect(WordSize.s8.bits, 8);
      expect(WordSize.s16.bits, 16);
      expect(WordSize.s32.bits, 32);
      expect(WordSize.s64.bits, 64);
    });

    test('op classification', () {
      expect(ProgOpType.not.isBinary, isFalse);
      expect(ProgOpType.add.isBinary, isTrue);
      expect(ProgOpType.and.isBitwise, isTrue);
      expect(ProgOpType.add.isBitwise, isFalse);
    });
  });
}
