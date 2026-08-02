import '../../../core/math/angle_mode.dart';

/// Keypad mode for the calculator screen.
enum CalcMode { basic, scientific }

/// Immutable state of the calculator.
class CalculatorState {
  final String expression;
  final AngleMode angleMode;
  final CalcMode mode;
  final bool justEvaluated;
  final String? error;

  const CalculatorState({
    this.expression = '',
    this.angleMode = AngleMode.degrees,
    this.mode = CalcMode.scientific,
    this.justEvaluated = false,
    this.error,
  });

  CalculatorState copyWith({
    String? expression,
    AngleMode? angleMode,
    CalcMode? mode,
    bool? justEvaluated,
    String? error,
    bool clearError = false,
  }) {
    return CalculatorState(
      expression: expression ?? this.expression,
      angleMode: angleMode ?? this.angleMode,
      mode: mode ?? this.mode,
      justEvaluated: justEvaluated ?? this.justEvaluated,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
