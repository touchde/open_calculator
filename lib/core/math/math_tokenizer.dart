import 'math_error.dart';

enum TokenType {
  number,
  constant,
  identifier,
  plus,
  minus,
  star,
  slash,
  caret,
  percent,
  bang,
  lparen,
  rparen,
  comma,
  end,
}

class Token {
  final TokenType type;
  final String lexeme;
  final double value;

  const Token(this.type, this.lexeme, [this.value = 0]);

  @override
  String toString() => '$type($lexeme)';
}

/// Splits a math expression string into a flat list of tokens.
///
/// Understands unicode math symbols (× ÷ − π √ …) so the same renderer can be
/// shared between evaluation and LaTeX pretty-printing.
class MathTokenizer {
  /// Known named constants. Values are resolved by the evaluator.
  static const knownConstants = <String>{
    'pi',
    'e',
    'tau',
    'phi',
    'ln2',
    'ln10',
  };

  /// Maps unicode keyboard symbols onto the ascii tokens the engine works with.
  static String sanitize(String input) {
    var s = input;
    s = s.replaceAll('×', '*');
    s = s.replaceAll('÷', '/');
    s = s.replaceAll('\u2212', '-'); // minus sign
    s = s.replaceAll('−', '-');
    s = s.replaceAll('π', 'pi');
    s = s.replaceAll('\u03c0', 'pi');
    s = s.replaceAll('√', 'sqrt');
    s = s.replaceAll('\u221a', 'sqrt');
    s = s.replaceAll('∞', 'infinity');
    return s;
  }

  static List<Token> tokenize(String raw) {
    if (raw.isEmpty) return const [];
    final input = sanitize(raw);
    final tokens = <Token>[];
    var i = 0;
    final n = input.length;

    while (i < n) {
      final c = input[i];
      if (c == ' ') {
        i++;
        continue;
      }
      if (_isDigit(c) || (c == '.' && _isDigit(input[i + 1]))) {
        var j = i;
        var seenDot = false;
        while (j < n && (_isDigit(input[j]) || (input[j] == '.' && !seenDot))) {
          if (input[j] == '.') seenDot = true;
          j++;
        }
        if (j < n && (input[j] == 'e' || input[j] == 'E')) {
          var k = j + 1;
          if (k < n && (input[k] == '+' || input[k] == '-')) k++;
          if (k < n && _isDigit(input[k])) {
            while (k < n && _isDigit(input[k])) {
              k++;
            }
            j = k;
          }
        }
        final lexeme = input.substring(i, j);
        tokens.add(Token(TokenType.number, lexeme, double.parse(lexeme)));
        i = j;
        continue;
      }
      if (_isLetter(c) || c == '_') {
        var j = i;
        while (j < n && (_isLetter(input[j]) || _isDigit(input[j]) || input[j] == '_')) {
          j++;
        }
        final lexeme = input.substring(i, j).toLowerCase();
        if (knownConstants.contains(lexeme)) {
          tokens.add(Token(TokenType.constant, lexeme));
        } else {
          tokens.add(Token(TokenType.identifier, lexeme));
        }
        i = j;
        continue;
      }
      switch (c) {
        case '+':
          tokens.add(const Token(TokenType.plus, '+'));
          break;
        case '-':
          tokens.add(const Token(TokenType.minus, '-'));
          break;
        case '*':
          tokens.add(const Token(TokenType.star, '*'));
          break;
        case '/':
          tokens.add(const Token(TokenType.slash, '/'));
          break;
        case '^':
          tokens.add(const Token(TokenType.caret, '^'));
          break;
        case '%':
          tokens.add(const Token(TokenType.percent, '%'));
          break;
        case '!':
          tokens.add(const Token(TokenType.bang, '!'));
          break;
        case '(':
          tokens.add(const Token(TokenType.lparen, '('));
          break;
        case ')':
          tokens.add(const Token(TokenType.rparen, ')'));
          break;
        case ',':
          tokens.add(const Token(TokenType.comma, ','));
          break;
        default:
          throw MathException(MathErrorType.syntax, "Unknown character '$c'");
      }
      i++;
    }
    tokens.add(const Token(TokenType.end, ''));
    return tokens;
  }

  static bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  static bool _isLetter(String c) {
    final o = c.codeUnitAt(0);
    return (o >= 65 && o <= 90) || (o >= 97 && o <= 122);
  }
}
