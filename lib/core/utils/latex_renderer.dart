import '../math/math_tokenizer.dart';

/// Translates a calculator expression into LaTeX math markup for
/// high-quality display with flutter_math_fork.
///
/// Falls back to escaped plain text when the input cannot be parsed
/// (e.g. while the user is still typing).
class LatexRenderer {
  static String toLatex(String expression) {
    if (expression.trim().isEmpty) return '';
    try {
      final tokens = MathTokenizer.tokenize(expression);
      if (tokens.length <= 1) return _escapePlain(expression);
      return _Builder(tokens).build();
    } catch (_) {
      return _escapePlain(expression);
    }
  }

  static String _escapePlain(String s) {
    return s
        .replaceAll(r'\', r'\textbackslash ')
        .replaceAll('&', r'\&')
        .replaceAll('%', r'\%')
        .replaceAll(r'$', r'\$')
        .replaceAll('#', r'\#')
        .replaceAll('_', r'\_')
        .replaceAll('{', r'\{')
        .replaceAll('}', r'\}')
        .replaceAll('^', r'\textasciicircum ');
  }

  static const _constantLatex = <String, String>{
    'pi': r'\pi',
    'e': 'e',
    'tau': r'\tau',
    'phi': r'\varphi',
    'ln2': r'\ln 2',
    'ln10': r'\ln 10',
    'inf': r'\infty',
    'infinity': r'\infty',
  };
}

class _Builder {
  _Builder(this.tokens);

  final List<Token> tokens;
  int _i = 0;

  Token get _current => tokens[_i];
  bool get _isEnd => _current.type == TokenType.end;

  void _advance() {
    if (_i < tokens.length - 1) _i++;
  }

  String build() => _renderSum();

  String _renderSum() {
    var left = _renderProduct();
    while (true) {
      if (_current.type == TokenType.plus) {
        _advance();
        left += ' + ${_renderProduct()}';
      } else if (_current.type == TokenType.minus) {
        _advance();
        left += ' - ${_renderProduct()}';
      } else {
        break;
      }
    }
    return left;
  }

  String _renderProduct() {
    var left = _renderFactor();
    while (true) {
      final t = _current.type;
      if (t == TokenType.star) {
        _advance();
        left += ' \\times ${_renderFactor()}';
      } else if (t == TokenType.slash) {
        _advance();
        final den = _renderFactor();
        left = '\\frac{$left}{$den}';
      } else if (_startsPrimary(t)) {
        left += _renderFactor();
      } else {
        break;
      }
    }
    return left;
  }

  String _renderFactor() {
    var s = _renderPrimary();
    while (true) {
      final t = _current.type;
      if (t == TokenType.caret) {
        _advance();
        final exp = _renderFactor();
        s = '$s^{$exp}';
      } else if (t == TokenType.bang) {
        _advance();
        s = '$s!';
      } else if (t == TokenType.percent) {
        _advance();
        s = '$s\\%';
      } else {
        break;
      }
    }
    return s;
  }

  String _renderPrimary() {
    final t = _current.type;
    switch (t) {
      case TokenType.number:
        final s = _current.lexeme;
        _advance();
        return _renderNumber(s);
      case TokenType.constant:
        final s = _current.lexeme;
        _advance();
        return LatexRenderer._constantLatex[s] ?? s;
      case TokenType.minus:
        _advance();
        return '-${_renderFactor()}';
      case TokenType.plus:
        _advance();
        return _renderFactor();
      case TokenType.lparen:
        _advance();
        final inner = _renderSum();
        if (_current.type != TokenType.rparen) return r'\left(' + inner;
        _advance();
        return r'\left(' + inner + r'\right)';
      case TokenType.identifier:
        final name = _current.lexeme;
        _advance();
        if (_current.type == TokenType.lparen) {
          _advance();
          final args = <String>[];
          while (_current.type != TokenType.rparen) {
            if (_isEnd) break;
            args.add(_renderSum());
            if (_current.type == TokenType.comma) {
              _advance();
            } else {
              break;
            }
          }
          if (_current.type == TokenType.rparen) _advance();
          return _renderFunction(name, args);
        }
        return '\\mathrm{$name}';
      default:
        _advance();
        return '';
    }
  }

  String _renderNumber(String s) {
    final m = RegExp(r'^([\d.]+)[eE]([+-]?\d+)$').firstMatch(s);
    if (m != null) {
      final exp = m.group(2)!.replaceFirst('+', '');
      return '${m.group(1)} \\times 10^{$exp}';
    }
    return s;
  }

  String _renderFunction(String name, List<String> args) {
    String one() => args.isEmpty ? '' : args.first;
    String joined() => args.join(', ');
    String paren(String inner) => inner.isEmpty ? '' : '\\left($inner\\right)';
    switch (name) {
      case 'sqrt':
        return '\\sqrt{${one()}}';
      case 'cbrt':
        return '\\sqrt[3]{${one()}}';
      case 'root':
        return args.length == 2
            ? '\\sqrt[${args[1]}]{${args[0]}}'
            : '\\sqrt{${one()}}';
      case 'abs':
        return '\\left|${one()}\\right|';
      case 'floor':
        return '\\left\\lfloor ${one()}\\right\\rfloor';
      case 'ceil':
        return '\\left\\lceil ${one()}\\right\\rceil';
      case 'sin':
      case 'cos':
      case 'tan':
      case 'sinh':
      case 'cosh':
      case 'tanh':
        return '\\$name${paren(joined())}';
      case 'asin':
      case 'acos':
      case 'atan':
        final latex = switch (name) {
          'asin' => '\\arcsin',
          'acos' => '\\arccos',
          _ => '\\arctan',
        };
        return '$latex${paren(joined())}';
      case 'asinh':
      case 'acosh':
      case 'atanh':
        final latex = switch (name) {
          'asinh' => '\\operatorname{arsinh}',
          'acosh' => '\\operatorname{arcosh}',
          _ => '\\operatorname{artanh}',
        };
        return '$latex${paren(joined())}';
      case 'ln':
        return '\\ln${paren(joined())}';
      case 'log':
      case 'log10':
        return '\\log_{10}${paren(one())}';
      case 'log2':
        return '\\log_{2}${paren(one())}';
      case 'logb':
        return args.length == 2
            ? '\\log_{${args[1]}}${paren(args[0])}'
            : '\\log${paren(joined())}';
      case 'exp':
        return 'e^{${one()}}';
      case 'gcd':
        return '\\operatorname{gcd}${paren(joined())}';
      case 'lcm':
        return '\\operatorname{lcm}${paren(joined())}';
      case 'min':
        return '\\min${paren(joined())}';
      case 'max':
        return '\\max${paren(joined())}';
      case 'npr':
        return args.length == 2
            ? '_{${args[0]}}P_{${args[1]}}'
            : '\\operatorname{P}';
      case 'ncr':
        return args.length == 2
            ? '_{${args[0]}}C_{${args[1]}}'
            : '\\operatorname{C}';
      case 'mod':
        return '\\operatorname{mod}${paren(joined())}';
      case 'pct':
        return args.isEmpty ? '' : '${joined()}\\%';
      case 'hypot':
        return '\\operatorname{hypot}${paren(joined())}';
      case 'sign':
        return '\\operatorname{sgn}${paren(one())}';
      case 'trunc':
        return '\\operatorname{trunc}${paren(one())}';
      case 'factorial':
        return '${one()}!';
      default:
        return '\\mathrm{$name}${paren(joined())}';
    }
  }

  static bool _startsPrimary(TokenType t) {
    switch (t) {
      case TokenType.number:
      case TokenType.constant:
      case TokenType.identifier:
      case TokenType.lparen:
        return true;
      default:
        return false;
    }
  }
}
