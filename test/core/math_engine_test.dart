import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/core/math/angle_mode.dart';
import 'package:open_calculator/core/math/math_evaluator.dart';

String eval(String expr, [AngleMode mode = AngleMode.degrees]) {
  final r = MathEvaluatorService().evaluate(expr, mode);
  return r.ok ? r.formattedValue! : r.message;
}

void main() {
  group('basic arithmetic', () {
    test('addition', () {
      expect(eval('2+3'), '5');
      expect(eval('0.1+0.2'), '0.3');
      expect(eval('999999999999+1'), '1,000,000,000,000');
    });

    test('subtraction', () {
      expect(eval('5-3'), '2');
      expect(eval('3-5'), '-2');
    });

    test('multiplication', () {
      expect(eval('6*7'), '42');
      expect(eval('12×12'), '144');
    });

    test('division', () {
      expect(eval('10/2'), '5');
      expect(eval('1/3'), '0.333333333333');
      expect(eval('10/2/5'), '1');
    });

    test('operator precedence', () {
      expect(eval('2+3*4'), '14');
      expect(eval('(2+3)*4'), '20');
      expect(eval('2*3+4'), '10');
      expect(eval('2+3+4'), '9');
    });

    test('left associativity', () {
      expect(eval('10-3-2'), '5');
      expect(eval('20/4/2'), '2.5');
      expect(eval('8/2*4'), '16');
    });

    test('unary minus', () {
      expect(eval('-3'), '-3');
      expect(eval('--3'), '3');
      expect(eval('-3^2'), '-9');
      expect(eval('(-3)^2'), '9');
      expect(eval('2^-2'), '0.25');
      expect(eval('5+-3'), '2');
      expect(eval('5-(-3)'), '8');
    });
  });

  group('powers and roots', () {
    test('power operator', () {
      expect(eval('2^3'), '8');
      expect(eval('2^3^2'), '512');
      expect(eval('2^0'), '1');
      expect(eval('0^0'), '1');
      expect(eval('4^0.5'), '2');
    });

    test('sqrt and cbrt', () {
      expect(eval('sqrt(16)'), '4');
      expect(eval('sqrt(2)'), '1.41421356237');
      expect(eval('cbrt(27)'), '3');
      expect(eval('cbrt(-8)'), '-2');
    });

    test('nth root', () {
      expect(eval('root(16,4)'), '2');
      expect(eval('root(-8,3)'), '-2');
      expect(eval('root(8,0)'), 'Domain Error');
    });
  });

  group('percent and factorial', () {
    test('postfix percent', () {
      expect(eval('50%'), '0.5');
      expect(eval('100+50%'), '100.5');
      expect(eval('200%'), '2');
    });

    test('factorial', () {
      expect(eval('0!'), '1');
      expect(eval('1!'), '1');
      expect(eval('5!'), '120');
      expect(eval('3!+5'), '11');
      expect(eval('100!'), '9.33262154439 \u00d7 10^157');
      expect(eval('3.5!'), '11.6317283966');
      expect(eval('(-5)!'), 'Domain Error');
      expect(eval('171!'), 'Overflow');
    });
  });

  group('constants', () {
    test('pi', () {
      expect(eval('π'), '3.14159265359');
      expect(eval('2π'), '6.28318530718');
      expect(eval('2π^2'), '19.7392088022');
    });

    test('e', () {
      expect(eval('e'), '2.71828182846');
      expect(eval('2e'), '5.43656365692');
    });

    test('scientific notation', () {
      expect(eval('2.5e3'), '2,500');
      expect(eval('1e15'), '1 \u00d7 10^15');
      expect(eval('1.5e-4'), '0.00015');
    });
  });

  group('trigonometry', () {
    test('degrees mode', () {
      expect(eval('sin(30)'), '0.5');
      expect(eval('cos(60)'), '0.5');
      expect(eval('tan(45)'), '1');
      expect(eval('asin(0.5)'), '30');
      expect(eval('acos(1)'), '0');
      expect(eval('atan(1)'), '45');
      expect(eval('sin(90)+cos(0)'), '2');
    });

    test('radians mode', () {
      expect(eval('sin(pi/2)', AngleMode.radians), '1');
      expect(eval('cos(pi)', AngleMode.radians), '-1');
      expect(eval('tan(pi/4)', AngleMode.radians), '1');
      expect(eval('asin(1)', AngleMode.radians), '1.57079632679');
    });

    test('gradians mode', () {
      expect(eval('sin(100)', AngleMode.gradians), '1');
      expect(eval('cos(200)', AngleMode.gradians), '-1');
      expect(eval('sin(50)', AngleMode.gradians), '0.707106781187');
    });

    test('hyperbolic', () {
      expect(eval('sinh(0)'), '0');
      expect(eval('cosh(0)'), '1');
      expect(eval('tanh(0)'), '0');
      expect(eval('acosh(1)'), '0');
    });

    test('trig domains', () {
      expect(eval('asin(2)'), 'Domain Error');
      expect(eval('acos(-2)'), 'Domain Error');
    });
  });

  group('logarithms', () {
    test('natural log', () {
      expect(eval('ln(1)'), '0');
      expect(eval('ln(e)'), '1');
      expect(eval('ln(e^2)'), '2');
    });

    test('base-10 log', () {
      expect(eval('log(1000)'), '3');
      expect(eval('log10(100000)'), '5');
      expect(eval('log(100)'), '2');
    });

    test('base-2 and custom base', () {
      expect(eval('log2(8)'), '3');
      expect(eval('logb(27,3)'), '3');
      expect(eval('log2(1024)'), '10');
    });

    test('log domains', () {
      expect(eval('ln(0)'), 'Domain Error');
      expect(eval('ln(-1)'), 'Domain Error');
      expect(eval('log(-5)'), 'Domain Error');
      expect(eval('logb(2,1)'), 'Domain Error');
    });

    test('exp', () {
      expect(eval('exp(0)'), '1');
      expect(eval('exp(1)'), '2.71828182846');
    });
  });

  group('integer and combinatorics functions', () {
    test('abs', () {
      expect(eval('abs(-5)'), '5');
      expect(eval('abs(5)'), '5');
    });

    test('floor/ceil/round/trunc', () {
      expect(eval('floor(2.7)'), '2');
      expect(eval('floor(-2.1)'), '-3');
      expect(eval('ceil(2.1)'), '3');
      expect(eval('round(2.5)'), '3');
      expect(eval('round(2.4)'), '2');
      expect(eval('trunc(-2.9)'), '-2');
    });

    test('sign', () {
      expect(eval('sign(-5)'), '-1');
      expect(eval('sign(0)'), '0');
      expect(eval('sign(5)'), '1');
    });

    test('min/max', () {
      expect(eval('min(3,1,2)'), '1');
      expect(eval('max(3,1,2)'), '3');
      expect(eval('min(-1,-5)'), '-5');
    });

    test('gcd/lcm', () {
      expect(eval('gcd(12,18)'), '6');
      expect(eval('gcd(48,36,24)'), '12');
      expect(eval('lcm(4,6)'), '12');
      expect(eval('lcm(12,18)'), '36');
    });

    test('permutation & combination', () {
      expect(eval('npr(5,2)'), '20');
      expect(eval('npr(10,3)'), '720');
      expect(eval('ncr(5,2)'), '10');
      expect(eval('ncr(10,3)'), '120');
      expect(eval('ncr(49,6)'), '13,983,816');
      expect(eval('npr(3,5)'), 'Domain Error');
    });

    test('mod and pct', () {
      expect(eval('mod(7,3)'), '1');
      expect(eval('mod(-5,3)'), '1');
      expect(eval('mod(-7,3)'), '2');
      expect(eval('mod(10,2)'), '0');
      expect(eval('pct(50)'), '0.5');
      expect(eval('pct(200,10)'), '20');
    });
  });

  group('implicit multiplication', () {
    test('constant juxtaposition', () {
      expect(eval('2π', AngleMode.radians), '6.28318530718');
      expect(eval('1/2π', AngleMode.radians), '0.159154943092');
      expect(eval('2π/4'), '1.57079632679');
    });

    test('parenthesis juxtaposition', () {
      expect(eval('2(3+4)'), '14');
      expect(eval('(1+2)(3+4)'), '21');
      expect(eval('(2+3)(5-1)'), '20');
      expect(eval('3(4)'), '12');
    });

    test('function juxtaposition', () {
      expect(eval('3sin(30)'), '1.5');
      expect(eval('2sqrt(9)'), '6');
    });

    test('power + implicit ordering', () {
      // implicit multiplication binds tighter than power's right operand
      expect(eval('2^2π', AngleMode.radians), startsWith('77.88'));
    });
  });

  group('errors', () {
    test('division by zero', () {
      expect(eval('1/0'), 'Division by Zero');
      expect(eval('5/0'), 'Division by Zero');
      expect(eval('0/0'), 'Division by Zero');
    });

    test('domain errors', () {
      expect(eval('sqrt(-4)'), 'Domain Error');
      expect(eval('(-8)^0.5'), 'Negative base to non-integer power');
      expect(eval('log(0)'), 'Domain Error');
    });

    test('syntax errors', () {
      expect(eval(''), 'Empty expression');
      expect(eval('5+'), 'Syntax Error');
      expect(eval('5+*3'), 'Syntax Error');
      expect(eval(')'), 'Syntax Error');
      expect(eval('(1+2'), 'Missing )');
      expect(eval('()'), 'Syntax Error');
      expect(eval('foo(2)'), "Unknown function 'foo'");
      expect(eval('2+'), 'Syntax Error');
    });

    test('invalid arguments', () {
      expect(eval('sqrt()'), 'Invalid Argument');
      expect(eval('min()'), 'Invalid Argument');
      expect(eval('ncr(2)'), 'Invalid Argument');
      expect(eval('sin(1,2)'), 'Invalid Argument');
    });

    test('overflow', () {
      expect(eval('10^400'), 'Overflow');
      expect(eval('171!'), 'Overflow');
    });
  });

  group('large and small numbers', () {
    test('large integer grouping', () {
      expect(eval('1234567890*1000'), '1,234,567,890,000');
    });

    test('scientific notation switch', () {
      expect(eval('999999999999999'), '999,999,999,999,999');
      expect(eval('1e15'), '1 \u00d7 10^15');
      expect(eval('1e-9'), '0.000000001');
      expect(eval('1e-10'), '1 \u00d7 10^-10');
      expect(eval('1e-100'), '1 \u00d7 10^-100');
    });
  });
}
