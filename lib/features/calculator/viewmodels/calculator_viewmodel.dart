import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/math/angle_mode.dart';
import '../../../core/math/math_evaluator.dart';
import '../models/calculator_state.dart';

/// ChangeNotifier view model driving the calculator screen.
class CalculatorViewModel extends ChangeNotifier {
  final MathEvaluatorService _evaluator = MathEvaluatorService();

  CalculatorState _state = const CalculatorState();
  CalculatorState get state => _state;

  static final RegExp _opStart = RegExp(r'^[)\u00d7\u00f7^%!]');
  static final RegExp _isOp = RegExp(r'[+\-\u00d7\u00f7^%!]');
  static final RegExp _isOpenParen = RegExp(r'[+\-\u00d7\u00f7^%!(]');

  /// Live result preview. Empty string when not meaningful.
  String get liveResult {
    final expr = _state.expression;
    if (expr.isEmpty) return '';
    if (!MathEvaluatorService.isBalanced(expr)) return '';
    if (!MathEvaluatorService.isComplete(expr)) return '';
    final r = _evaluator.evaluate(expr, _state.angleMode);
    return r.ok ? r.formattedValue! : r.message;
  }

  bool get hasExpression => _state.expression.isNotEmpty;

  /// LaTeX for the display; falls back to plain text when incomplete.
  void input(String token) {
    if (token.isEmpty) return;
    final expr = _state.expression;
    final isOperator = _isOp.hasMatch(token);

    if (expr.isEmpty && _opStart.hasMatch(token)) return;

    if (_state.justEvaluated) {
      final startsNew =
          token != ')' && !isOperator || token == 'π' || token == '(';
      if (startsNew) {
        _state = _state.copyWith(expression: '', justEvaluated: false);
      }
    }

    final current = _state.expression;
    if (current.isNotEmpty) {
      final last = current[current.length - 1];
      if (isOperator && _isOp.hasMatch(last)) return;
      if (token == ')' && _isOp.hasMatch(last)) return;
      if (token == '.' && _hasDecimalInCurrentNumber(current)) return;
    }

    _state = _state.copyWith(
      expression: current + token,
      justEvaluated: false,
      clearError: true,
    );
    notifyListeners();
  }

  static bool _hasDecimalInCurrentNumber(String expr) {
    var i = expr.length - 1;
    while (i >= 0) {
      final c = expr[i];
      if (RegExp(r'[+\-\u00d7\u00f7^%!(]').hasMatch(c)) break;
      if (c == '.') return true;
      i--;
    }
    return false;
  }

  void inputFunction(String name) {
    final expr = _state.expression;
    if (expr.isNotEmpty && !_isOpenParen.hasMatch(expr[expr.length - 1])) {
      _state = _state.copyWith(expression: '$expr\u00d7$name(');
    } else {
      _state = _state.copyWith(expression: '$expr$name(');
    }
    notifyListeners();
  }

  void inputConstant(String constant) => input(constant);

  void backspace() {
    if (_state.expression.isEmpty) return;
    _state = _state.copyWith(
      expression: _state.expression.substring(0, _state.expression.length - 1),
      justEvaluated: false,
      clearError: true,
    );
    notifyListeners();
  }

  void clear() {
    _state = const CalculatorState(
      angleMode: AngleMode.degrees,
      mode: CalcMode.scientific,
    );
    notifyListeners();
  }

  void toggleSign() {
    var expr = _state.expression;
    if (expr.isEmpty) {
      _state = _state.copyWith(expression: '-', clearError: true);
      notifyListeners();
      return;
    }
    final last = expr[expr.length - 1];
    if (RegExp(r'[+\-\u00d7\u00f7^%!(]').hasMatch(last)) {
      _state = _state.copyWith(expression: '$expr-', clearError: true);
      notifyListeners();
      return;
    }
    // Wrap the trailing number in a negation.
    var i = expr.length - 1;
    while (i >= 0) {
      final c = expr[i];
      if (RegExp(r'[+\-\u00d7\u00f7^%!(]').hasMatch(c)) break;
      i--;
    }
    final head = expr.substring(0, i + 1);
    final tail = expr.substring(i + 1);
    if (tail.startsWith('-')) {
      expr = '$head${tail.substring(1)}';
    } else {
      expr = '$head(-$tail)';
    }
    _state = _state.copyWith(expression: expr, clearError: true);
    notifyListeners();
  }

  void equals() {
    final expr = _state.expression;
    if (expr.isEmpty) return;
    final r = _evaluator.evaluate(expr, _state.angleMode);
    if (r.ok) {
      _state = _state.copyWith(
        expression: r.formattedValue!,
        justEvaluated: true,
        clearError: true,
      );
    } else {
      _state = _state.copyWith(error: r.message, justEvaluated: false);
    }
    notifyListeners();
  }

  void setAngleMode(AngleMode mode) {
    if (mode == _state.angleMode) return;
    _state = _state.copyWith(angleMode: mode, clearError: true);
    notifyListeners();
  }

  void setMode(CalcMode mode) {
    if (mode == _state.mode) return;
    _state = _state.copyWith(mode: mode, clearError: true);
    notifyListeners();
  }

  /// Number of unclosed opening parentheses.
  int get parenBalance =>
      math.max(0, MathEvaluatorService.parenDepth(_state.expression));
}
