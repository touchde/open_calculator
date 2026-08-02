/// Error types surfaced by the calculation engines.
enum MathErrorType {
  syntax,
  domain,
  divideByZero,
  overflow,
  range,
  invalidArgument,
  tooComplex;

  String get message => switch (this) {
        MathErrorType.syntax => 'Syntax Error',
        MathErrorType.domain => 'Domain Error',
        MathErrorType.divideByZero => 'Division by Zero',
        MathErrorType.overflow => 'Overflow',
        MathErrorType.range => 'Range Error',
        MathErrorType.invalidArgument => 'Invalid Argument',
        MathErrorType.tooComplex => 'Expression Too Complex',
      };
}

/// Thrown by the math engine whenever an evaluation cannot produce a value.
class MathException implements Exception {
  final MathErrorType type;
  final String? detail;

  const MathException(this.type, [this.detail]);

  String get message => detail ?? type.message;

  @override
  String toString() => message;
}
