import 'angle_mode.dart';
import 'math_engine.dart';
import 'math_error.dart';
import 'math_formatter.dart';
import 'math_tokenizer.dart';

/// Result of evaluating an expression. Either carries a value or an error.
class MathResult {
  final bool ok;
  final double? value;
  final MathErrorType? error;
  final String? errorDetail;

  const MathResult._({required this.ok, this.value, this.error, this.errorDetail});

  const MathResult.success(double v)
      : this._(ok: true, value: v, error: null, errorDetail: null);

  const MathResult.failure(MathErrorType e, [String? detail])
      : this._(ok: false, value: null, error: e, errorDetail: detail);

  String? get formattedValue => ok ? MathFormatter.format(value!) : null;

  String get message => ok
      ? MathFormatter.format(value!)
      : (errorDetail ?? error!.message);
}

/// Public entry point used by the UI layer and tests.
class MathEvaluatorService {
  MathResult evaluate(String expression, AngleMode angleMode) {
    try {
      final v = MathEngine.evaluate(expression, angleMode);
      return MathResult.success(v);
    } on MathException catch (e) {
      return MathResult.failure(e.type, e.detail);
    } catch (_) {
      return const MathResult.failure(MathErrorType.syntax);
    }
  }

  /// True when the parenthesis are balanced (safe to attempt evaluation).
  static bool isBalanced(String expression) {
    var depth = 0;
    for (var i = 0; i < expression.length; i++) {
      final c = expression[i];
      if (c == '(') depth++;
      if (c == ')') {
        depth--;
        if (depth < 0) return false;
      }
    }
    return depth == 0;
  }

  /// True when the string ends in a way that permits continuing the number,
  /// e.g. after a digit, `.`, or `)`. Used to decide whether the live preview
  /// should run.
  static bool isComplete(String expression) {
    if (expression.isEmpty) return false;
    final last = expression[expression.length - 1];
    return !RegExp(r'[+\-\u00d7\u00f7^%.(!,×÷]').hasMatch(last);
  }

  /// Counts parenthesis balance depth of the expression.
  static int parenDepth(String expression) {
    var depth = 0;
    for (var i = 0; i < expression.length; i++) {
      final c = expression[i];
      if (c == '(') depth++;
      if (c == ')') depth--;
    }
    return depth;
  }

  /// Convenience: tokenize for reuse by the LaTeX renderer.
  static List<Token> tokenize(String expression) => MathTokenizer.tokenize(expression);
}
