import 'dart:math' as math;

import 'angle_mode.dart';
import 'math_error.dart';
import 'math_tokenizer.dart';

/// Precedence levels (higher binds tighter).
const _precSum = 2;
const _precMul = 3;
const _precImplicit = 4;
const _precPower = 5;
const _precPowerRight = 4;
const _precUnary = 5;

/// A recursive-descent / Pratt expression evaluator.
///
/// Supports:
///  - arithmetic:  + - * / ^ ! % (postfix percent)
///  - implicit multiplication: `2π`, `2(3+4)`, `2sin(30)`, `(1+2)(3+4)`
///  - constants:  pi, e, tau, phi, ln2, ln10
///  - functions:  sqrt, cbrt, root, abs, hypot, exp, ln, log, log10, log2,
///                logb, sin, cos, tan, asin, acos, atan, sinh, cosh, tanh,
///                asinh, acosh, atanh, floor, ceil, round, trunc, sign,
///                min, max, gcd, lcm, nPr, nCr, factorial, mod, pct
class MathEngine {
  MathEngine._(this._tokens, this.angleMode) {
    _pos = 0;
    _current = _tokens[0];
  }

  final List<Token> _tokens;
  final AngleMode angleMode;
  int _pos = 0;
  Token _current = const Token(TokenType.end, '');

  static final _constants = <String, double>{
    'pi': math.pi,
    'e': math.e,
    'tau': 2 * math.pi,
    'phi': (1 + math.sqrt(5)) / 2,
    'ln2': math.ln2,
    'ln10': math.ln10,
    'inf': double.infinity,
    'infinity': double.infinity,
  };

  /// Evaluates [expression] and returns the numeric value.
  static double evaluate(String expression, AngleMode angleMode) {
    if (expression.trim().isEmpty) {
      throw const MathException(MathErrorType.syntax, 'Empty expression');
    }
    final tokens = MathTokenizer.tokenize(expression);
    final engine = MathEngine._(tokens, angleMode);
    final result = engine._parse(0);
    if (!engine._isEnd && engine._current.type != TokenType.rparen) {
      throw const MathException(MathErrorType.syntax, 'Unexpected token');
    }
    if (result.isNaN) {
      throw const MathException(MathErrorType.domain, 'Undefined result');
    }
    if (result.isInfinite) {
      throw const MathException(MathErrorType.overflow, 'Overflow');
    }
    return result;
  }

  bool get _isEnd => _current.type == TokenType.end;

  void _advance() {
    _pos++;
    _current = _tokens[_pos];
  }

  double _parse(int minBp) {
    var left = _parsePrefix();

    while (true) {
      while (_current.type == TokenType.bang) {
        _advance();
        left = _factorial(left);
      }
      while (_current.type == TokenType.percent) {
        _advance();
        left = left / 100.0;
      }
      if (_isEnd || _current.type == TokenType.rparen || _current.type == TokenType.comma) {
        break;
      }
      final t = _current.type;
      if (t == TokenType.plus) {
        if (_precSum < minBp) return left;
        _advance();
        left = left + _parse(_precSum + 1);
      } else if (t == TokenType.minus) {
        if (_precSum < minBp) return left;
        _advance();
        left = left - _parse(_precSum + 1);
      } else if (t == TokenType.star) {
        if (_precMul < minBp) return left;
        _advance();
        left = left * _parse(_precMul + 1);
      } else if (t == TokenType.slash) {
        if (_precMul < minBp) return left;
        _advance();
        final den = _parse(_precMul + 1);
        if (den == 0) {
          throw const MathException(MathErrorType.divideByZero);
        }
        left = left / den;
      } else if (t == TokenType.caret) {
        if (_precPower < minBp) return left;
        _advance();
        left = _power(left, _parse(_precPowerRight));
      } else if (_startsPrimary(t)) {
        if (_precImplicit < minBp) return left;
        left = left * _parse(_precImplicit + 1);
      } else {
        throw const MathException(MathErrorType.syntax);
      }
    }
    return left;
  }

  double _parsePrefix() {
    final t = _current.type;
    switch (t) {
      case TokenType.number:
        final v = _current.value;
        _advance();
        return v;
      case TokenType.constant:
        final v = _constants[_current.lexeme];
        _advance();
        if (v == null) throw const MathException(MathErrorType.syntax);
        return v;
      case TokenType.minus:
        _advance();
        return -_parse(_precUnary);
      case TokenType.plus:
        _advance();
        return _parse(_precUnary);
      case TokenType.lparen:
        _advance();
        final v = _parse(0);
        if (_current.type != TokenType.rparen) {
          throw const MathException(MathErrorType.syntax, 'Missing )');
        }
        _advance();
        return v;
      case TokenType.identifier:
        return _parseFunction();
      default:
        throw const MathException(MathErrorType.syntax);
    }
  }

  double _parseFunction() {
    final name = _current.lexeme;
    _advance();
    if (_current.type != TokenType.lparen) {
      throw MathException(MathErrorType.syntax, "Expected '(' after $name");
    }
    _advance();
    final args = <double>[];
    if (_current.type != TokenType.rparen) {
      while (true) {
        args.add(_parse(0));
        if (_current.type == TokenType.comma) {
          _advance();
          continue;
        }
        break;
      }
    }
    if (_current.type != TokenType.rparen) {
      throw const MathException(MathErrorType.syntax, "Missing ')'");
    }
    _advance();
    return _applyFunction(name, args);
  }

  double _applyFunction(String name, List<double> args) {
    void expectArity(int min, [int? max]) {
      final m = max ?? min;
      if (args.length < min || args.length > m) {
        throw const MathException(MathErrorType.invalidArgument);
      }
    }

    switch (name) {
      case 'sqrt':
        expectArity(1);
        final x = args[0];
        if (x < 0) throw const MathException(MathErrorType.domain);
        return math.sqrt(x);
      case 'cbrt':
        expectArity(1);
        final x = args[0];
        return x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
      case 'root':
        expectArity(2);
        final x = args[0];
        final n = args[1];
        if (n == 0) throw const MathException(MathErrorType.domain);
        if (x < 0) {
          if (n != n.truncateToDouble() || n.truncateToDouble().toInt().isEven) {
            throw const MathException(MathErrorType.domain);
          }
          return -math.pow(-x, 1 / n).toDouble();
        }
        return math.pow(x, 1 / n).toDouble();
      case 'abs':
        expectArity(1);
        return args[0].abs();
      case 'hypot':
        expectArity(2);
        return math.sqrt(args[0] * args[0] + args[1] * args[1]);
      case 'exp':
        expectArity(1);
        return math.exp(args[0]);
      case 'ln':
        expectArity(1);
        final x = args[0];
        if (x <= 0) throw const MathException(MathErrorType.domain);
        return math.log(x);
      case 'log':
      case 'log10':
        expectArity(1);
        final x = args[0];
        if (x <= 0) throw const MathException(MathErrorType.domain);
        return math.log(x) / math.ln10;
      case 'log2':
        expectArity(1);
        final x = args[0];
        if (x <= 0) throw const MathException(MathErrorType.domain);
        return math.log(x) / math.ln2;
      case 'logb':
        expectArity(2);
        final x = args[0];
        final b = args[1];
        if (x <= 0 || b <= 0 || b == 1) {
          throw const MathException(MathErrorType.domain);
        }
        return math.log(x) / math.log(b);
      case 'sin':
        expectArity(1);
        return math.sin(_toRadians(args[0]));
      case 'cos':
        expectArity(1);
        return math.cos(_toRadians(args[0]));
      case 'tan':
        expectArity(1);
        final v = math.tan(_toRadians(args[0]));
        if (v.isNaN) throw const MathException(MathErrorType.domain);
        return v;
      case 'asin':
        expectArity(1);
        final x = args[0];
        if (x < -1 || x > 1) throw const MathException(MathErrorType.domain);
        return _fromRadians(math.asin(x));
      case 'acos':
        expectArity(1);
        final x = args[0];
        if (x < -1 || x > 1) throw const MathException(MathErrorType.domain);
        return _fromRadians(math.acos(x));
      case 'atan':
        expectArity(1);
        return _fromRadians(math.atan(args[0]));
      case 'sinh':
        expectArity(1);
        final x = args[0];
        return (math.exp(x) - math.exp(-x)) / 2;
      case 'cosh':
        expectArity(1);
        final x = args[0];
        return (math.exp(x) + math.exp(-x)) / 2;
      case 'tanh':
        expectArity(1);
        final x = args[0];
        final e2 = math.exp(2 * x);
        return (e2 - 1) / (e2 + 1);
      case 'asinh':
        expectArity(1);
        return math.log(args[0] + math.sqrt(args[0] * args[0] + 1));
      case 'acosh':
        expectArity(1);
        final x = args[0];
        if (x < 1) throw const MathException(MathErrorType.domain);
        return math.log(x + math.sqrt(x * x - 1));
      case 'atanh':
        expectArity(1);
        final x = args[0];
        if (x.abs() >= 1) throw const MathException(MathErrorType.domain);
        return 0.5 * math.log((1 + x) / (1 - x));
      case 'floor':
        expectArity(1);
        return args[0].floorToDouble();
      case 'ceil':
        expectArity(1);
        return args[0].ceilToDouble();
      case 'round':
        expectArity(1);
        return args[0].roundToDouble();
      case 'trunc':
        expectArity(1);
        return args[0].truncateToDouble();
      case 'sign':
        expectArity(1);
        final x = args[0];
        return x > 0 ? 1.0 : (x < 0 ? -1.0 : 0.0);
      case 'min':
        if (args.isEmpty) throw const MathException(MathErrorType.invalidArgument);
        return args.reduce(math.min);
      case 'max':
        if (args.isEmpty) throw const MathException(MathErrorType.invalidArgument);
        return args.reduce(math.max);
      case 'gcd':
        if (args.length < 2) throw const MathException(MathErrorType.invalidArgument);
        var g = _toBigInt(args[0]);
        for (var i = 1; i < args.length; i++) {
          g = g.gcd(_toBigInt(args[i]));
        }
        return g.toDouble();
      case 'lcm':
        if (args.length < 2) throw const MathException(MathErrorType.invalidArgument);
        var l = _toBigInt(args[0]).abs();
        for (var i = 1; i < args.length; i++) {
          final b = _toBigInt(args[i]).abs();
          if (l == BigInt.zero || b == BigInt.zero) {
            l = BigInt.zero;
          } else {
            l = (l ~/ l.gcd(b)) * b;
          }
        }
        return l.toDouble();
      case 'npr':
        expectArity(2);
        return _permutation(args[0], args[1]);
      case 'ncr':
        expectArity(2);
        return _combination(args[0], args[1]);
      case 'factorial':
        expectArity(1);
        return _factorial(args[0]);
      case 'mod':
        expectArity(2);
        final a = args[0];
        final b = args[1];
        if (b == 0) throw const MathException(MathErrorType.divideByZero);
        return ((a % b) + b) % b;
      case 'pct':
        if (args.length == 1) return args[0] / 100.0;
        if (args.length == 2) return args[0] * args[1] / 100.0;
        throw const MathException(MathErrorType.invalidArgument);
      default:
        throw MathException(MathErrorType.syntax, "Unknown function '$name'");
    }
  }

  BigInt _toBigInt(double v) {
    if (!v.isFinite || v != v.truncateToDouble() || v.abs() > 1e15) {
      throw const MathException(MathErrorType.invalidArgument, 'Integer required');
    }
    return BigInt.from(v.toInt());
  }

  double _permutation(double n, double r) {
    final nInt = _toBigInt(n);
    final rInt = _toBigInt(r);
    if (rInt.isNegative || rInt > nInt) {
      throw const MathException(MathErrorType.domain);
    }
    var res = BigInt.one;
    var i = nInt;
    var c = BigInt.zero;
    while (c < rInt) {
      res *= i;
      i -= BigInt.one;
      c += BigInt.one;
    }
    return _bigToDouble(res);
  }

  double _combination(double n, double r) {
    final nInt = _toBigInt(n);
    final rInt = _toBigInt(r);
    if (rInt.isNegative || rInt > nInt) {
      throw const MathException(MathErrorType.domain);
    }
    final k = rInt < (nInt - rInt) ? rInt : (nInt - rInt);
    var res = BigInt.one;
    var i = BigInt.one;
    while (i <= k) {
      res = res * (nInt - k + i) ~/ i;
      i += BigInt.one;
    }
    return _bigToDouble(res);
  }

  double _bigToDouble(BigInt v) {
    final d = v.toDouble();
    if (d.isInfinite) throw const MathException(MathErrorType.overflow);
    return d;
  }

  double _factorial(double n) {
    if (n < 0) throw const MathException(MathErrorType.domain);
    if (n == 0 || n == 1) return 1;
    if (n > 170) throw const MathException(MathErrorType.overflow);
    if (n == n.truncateToDouble()) {
      var r = 1.0;
      for (var i = 2; i <= n.toInt(); i++) {
        r *= i;
      }
      return r;
    }
    return _gamma(n + 1);
  }

  /// Lanczos approximation of the gamma function.
  static double _gamma(double x) {
    const g = 7.0;
    const c = [
      0.99999999999980993,
      676.5203681218851,
      -1259.1392167224028,
      771.32342877765313,
      -176.61502916214059,
      12.507343278686905,
      -0.13857109526572012,
      9.9843695780195716e-6,
      1.5056327351493116e-7,
    ];
    if (x < 0.5) {
      return math.pi / (math.sin(math.pi * x) * _gamma(1 - x));
    }
    x -= 1;
    var a = c[0];
    final t = x + g + 0.5;
    for (var i = 1; i < c.length; i++) {
      a += c[i] / (x + i);
    }
    return math.sqrt(2 * math.pi) * math.pow(t, x + 0.5) * math.exp(-t) * a;
  }

  double _power(double a, double b) {
    if (a == 0 && b < 0) throw const MathException(MathErrorType.divideByZero);
    if (a < 0 && b != b.truncateToDouble()) {
      throw const MathException(MathErrorType.domain, 'Negative base to non-integer power');
    }
    final r = math.pow(a, b).toDouble();
    if (r.isNaN) throw const MathException(MathErrorType.domain);
    return r;
  }

  double _toRadians(double x) => switch (angleMode) {
        AngleMode.degrees => x * math.pi / 180,
        AngleMode.radians => x,
        AngleMode.gradians => x * math.pi / 200,
      };

  double _fromRadians(double x) => switch (angleMode) {
        AngleMode.degrees => x * 180 / math.pi,
        AngleMode.radians => x,
        AngleMode.gradians => x * 200 / math.pi,
      };

  static bool _startsPrimary(TokenType t) {
    switch (t) {
      case TokenType.number:
      case TokenType.constant:
      case TokenType.identifier:
      case TokenType.lparen:
      case TokenType.minus:
      case TokenType.plus:
        return true;
      default:
        return false;
    }
  }
}
