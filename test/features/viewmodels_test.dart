import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/core/math/angle_mode.dart';
import 'package:open_calculator/features/calculator/models/calculator_state.dart';
import 'package:open_calculator/features/calculator/viewmodels/calculator_viewmodel.dart';
import 'package:open_calculator/features/converter/viewmodels/converter_viewmodel.dart';
import 'package:open_calculator/features/programmer/models/programmer_enums.dart';
import 'package:open_calculator/features/programmer/viewmodels/programmer_viewmodel.dart';

void main() {
  group('CalculatorViewModel', () {
    test('input and live result', () {
      final vm = CalculatorViewModel();
      for (final t in ['2', '+', '3']) {
        vm.input(t);
      }
      expect(vm.state.expression, '2+3');
      expect(vm.liveResult, '5');
    });

    test('rejects leading operator and double operators', () {
      final vm = CalculatorViewModel();
      vm.input('×');
      expect(vm.state.expression, '');
      vm.input('5');
      vm.input('+');
      vm.input('-');
      expect(vm.state.expression, '5+');
    });

    test('equals replaces expression with formatted result', () {
      final vm = CalculatorViewModel();
      for (final t in ['2', '+', '3']) {
        vm.input(t);
      }
      vm.equals();
      expect(vm.state.expression, '5');
      expect(vm.state.justEvaluated, isTrue);
    });

    test('typing after equals starts a new expression', () {
      final vm = CalculatorViewModel();
      for (final t in ['2', '+', '3']) {
        vm.input(t);
      }
      vm.equals();
      vm.input('4');
      expect(vm.state.expression, '4');
    });

    test('continued calculation after equals', () {
      final vm = CalculatorViewModel();
      for (final t in ['2', '+', '3']) {
        vm.input(t);
      }
      vm.equals();
      vm.input('+');
      vm.input('4');
      vm.equals();
      expect(vm.state.expression, '9');
    });

    test('error stored on invalid expression', () {
      final vm = CalculatorViewModel();
      vm.input('2');
      vm.input('+');
      vm.equals();
      expect(vm.state.error, isNotNull);
    });

    test('angle mode affects trig evaluation', () {
      final vm = CalculatorViewModel();
      vm.inputFunction('sin');
      vm.input('9');
      vm.input('0');
      vm.input(')');
      expect(vm.liveResult, '1');
      vm.setAngleMode(AngleMode.radians);
      expect(vm.liveResult, '0.893996663601');
    });

    test('toggleSign wraps trailing number', () {
      final vm = CalculatorViewModel();
      for (final t in ['5', '+', '3']) {
        vm.input(t);
      }
      vm.toggleSign();
      expect(vm.state.expression, '5+(-3)');
      expect(vm.liveResult, '2');
    });

    test('mode and angle toggles', () {
      final vm = CalculatorViewModel();
      vm.setMode(CalcMode.basic);
      expect(vm.state.mode, CalcMode.basic);
      vm.setAngleMode(AngleMode.gradians);
      expect(vm.state.angleMode, AngleMode.gradians);
      vm.clear();
      expect(vm.state.expression, '');
      expect(vm.state.angleMode, AngleMode.degrees);
    });

    test('paren balance', () {
      final vm = CalculatorViewModel();
      vm.inputFunction('sqrt');
      expect(vm.parenBalance, 1);
      vm.input('9');
      vm.input(')');
      expect(vm.parenBalance, 0);
      expect(vm.liveResult, '3');
    });

    test('duplicate decimal point rejected', () {
      final vm = CalculatorViewModel();
      vm.input('1');
      vm.input('.');
      vm.input('5');
      vm.input('.');
      expect(vm.state.expression, '1.5');
    });

    test('backspace', () {
      final vm = CalculatorViewModel();
      vm.input('1');
      vm.input('2');
      vm.input('3');
      vm.backspace();
      expect(vm.state.expression, '12');
      vm.backspace();
      expect(vm.state.expression, '1');
    });
  });

  group('ProgrammerViewModel', () {
    test('digits and base switch reformats', () {
      final vm = ProgrammerViewModel();
      for (final d in ['1', '0']) {
        vm.enterDigit(d);
      }
      expect(vm.state.input, '10');
      vm.setBase(ProgrammerBase.hex);
      expect(vm.state.input, 'A');
      vm.setBase(ProgrammerBase.bin);
      expect(vm.state.input, '1010');
    });

    test('binary add chain', () {
      final vm = ProgrammerViewModel();
      for (final d in ['5']) {
        vm.enterDigit(d);
      }
      vm.enterOperator(ProgOpType.add);
      for (final d in ['3']) {
        vm.enterDigit(d);
      }
      vm.equals();
      expect(vm.state.input, '8');
    });

    test('operator chain evaluates left to right', () {
      final vm = ProgrammerViewModel();
      vm.enterDigit('2');
      vm.enterOperator(ProgOpType.add);
      vm.enterDigit('3');
      vm.enterOperator(ProgOpType.mul);
      vm.enterDigit('4');
      vm.equals();
      expect(vm.state.input, '20');
    });

    test('bitwise not via operator', () {
      final vm = ProgrammerViewModel();
      vm.setBase(ProgrammerBase.hex);
      vm.enterDigit('0');
      vm.enterOperator(ProgOpType.not);
      expect(vm.state.input, 'FFFFFFFFFFFFFFFF');
    });

    test('invalid digit for base ignored', () {
      final vm = ProgrammerViewModel();
      vm.setBase(ProgrammerBase.hex);
      vm.enterDigit('A');
      expect(vm.state.input, 'A');
      vm.setBase(ProgrammerBase.dec);
      vm.enterDigit('A');
      expect(vm.state.input, '10');
    });

    test('word size change reformats with masking', () {
      final vm = ProgrammerViewModel();
      vm.enterDigit('2');
      vm.enterDigit('5');
      vm.enterDigit('5');
      vm.setWordSize(WordSize.s8);
      expect(vm.state.input, '-1');
      vm.setSigned(false);
      expect(vm.state.input, '255');
      vm.enterDigit('1');
      expect(vm.state.input, '2551');
    });

    test('toggle sign', () {
      final vm = ProgrammerViewModel();
      vm.enterDigit('5');
      vm.toggleSign();
      expect(vm.state.input, '-5');
      vm.toggleSign();
      expect(vm.state.input, '5');
    });

    test('signed vs unsigned display', () {
      final vm = ProgrammerViewModel();
      vm.enterDigit('2');
      vm.enterDigit('5');
      vm.enterDigit('5');
      vm.setWordSize(WordSize.s8);
      vm.setSigned(false);
      expect(vm.state.input, '255');
      vm.setSigned(true);
      expect(vm.state.input, '-1');
    });

    test('backspace and clear', () {
      final vm = ProgrammerViewModel();
      for (final d in ['1', '2', '3']) {
        vm.enterDigit(d);
      }
      vm.backspace();
      vm.backspace();
      expect(vm.state.input, '1');
      vm.clear();
      expect(vm.state.input, '0');
      expect(vm.state.base, ProgrammerBase.dec);
    });
  });

  group('ConverterViewModel', () {
    test('defaults to first category', () {
      final vm = ConverterViewModel();
      expect(vm.state.categoryId, 'length');
      expect(vm.state.input, '1');
    });

    test('output converts', () {
      final vm = ConverterViewModel();
      vm.setInput('1000');
      expect(vm.state.from.symbol, 'mm');
      expect(vm.state.to.symbol, 'cm');
      expect(vm.output, '100');
    });

    test('swap exchanges units', () {
      final vm = ConverterViewModel();
      final from = vm.state.from.symbol;
      final to = vm.state.to.symbol;
      vm.swap();
      expect(vm.state.from.symbol, to);
      expect(vm.state.to.symbol, from);
    });

    test('select category resets units', () {
      final vm = ConverterViewModel();
      vm.selectCategory('temperature');
      expect(vm.state.categoryId, 'temperature');
      expect(vm.state.from.symbol, '°C');
      vm.setInput('100');
      expect(vm.output, '212');
    });

    test('currency conversion', () {
      final vm = ConverterViewModel();
      vm.selectCategory('currency');
      expect(vm.state.from.symbol, 'USD');
      expect(vm.state.to.symbol, 'EUR');
      vm.setInput('100');
      expect(vm.output, '92');
    });

    test('incompatible unit selection ignored', () {
      final vm = ConverterViewModel();
      final lenUnits = ConverterViewModel.categories
          .firstWhere((c) => c.id == 'length')
          .units;
      final massUnit = ConverterViewModel.categories
          .firstWhere((c) => c.id == 'mass')
          .units
          .first;
      vm.selectFrom(lenUnits.last);
      expect(vm.state.from.symbol, lenUnits.last.symbol);
      vm.selectFrom(massUnit);
      expect(vm.state.from.symbol, lenUnits.last.symbol);
    });

    test('clear resets input', () {
      final vm = ConverterViewModel();
      vm.setInput('9999');
      vm.clear();
      expect(vm.state.input, '1');
    });
  });
}
