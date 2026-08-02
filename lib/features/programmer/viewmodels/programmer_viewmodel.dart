import 'package:flutter/foundation.dart';

import '../../../core/math/math_error.dart';
import '../models/programmer_enums.dart';
import '../services/programmer_engine.dart';

/// Immutable snapshot of the programmer calculator state.
class ProgrammerState {
  final String input;
  final ProgrammerBase base;
  final WordSize wordSize;
  final bool signed;
  final BigInt? accumulator;
  final ProgOpType? pendingOp;
  final String? error;

  /// True when the next digit should start a fresh operand (right after an
  /// operator was pressed) instead of appending to the current input.
  final bool newOperand;

  const ProgrammerState({
    this.input = '0',
    this.base = ProgrammerBase.dec,
    this.wordSize = WordSize.s64,
    this.signed = true,
    this.accumulator,
    this.pendingOp,
    this.error,
    this.newOperand = false,
  });

  ProgrammerState copyWith({
    String? input,
    ProgrammerBase? base,
    WordSize? wordSize,
    bool? signed,
    BigInt? accumulator,
    ProgOpType? pendingOp,
    String? error,
    bool clearError = false,
    bool? newOperand,
  }) {
    return ProgrammerState(
      input: input ?? this.input,
      base: base ?? this.base,
      wordSize: wordSize ?? this.wordSize,
      signed: signed ?? this.signed,
      accumulator: accumulator ?? this.accumulator,
      pendingOp: pendingOp ?? this.pendingOp,
      error: clearError ? null : (error ?? this.error),
      newOperand: newOperand ?? this.newOperand,
    );
  }
}

/// ChangeNotifier view model driving the programmer calculator screen.
///
/// The displayed [input] always corresponds to the current [ProgrammerState.base];
/// changing base / word size / signedness reformats the value but keeps the
/// same internal integer.
class ProgrammerViewModel extends ChangeNotifier {
  ProgrammerState _state = const ProgrammerState();
  ProgrammerState get state => _state;

  BigInt get _current => ProgrammerEngine.parse(_state.input, _state.base);

  ProgrammerState _withValue(BigInt value) {
    return _state.copyWith(
      input: ProgrammerEngine.format(
        value,
        base: _state.base,
        size: _state.wordSize,
        signed: _state.signed,
      ),
      clearError: true,
    );
  }

  void enterDigit(String digit) {
    if (!_state.base.isDigitValid(digit)) return;
    final newText = _state.newOperand || _state.input == '0'
        ? digit
        : '${_state.input}$digit';
    _state = _state.copyWith(input: newText, newOperand: false, error: null);
    notifyListeners();
  }

  void enterOperator(ProgOpType op) {
    if (!op.isBinary) {
      _state = _withValue(ProgrammerEngine.applyUnary(_current, _state.wordSize));
      notifyListeners();
      return;
    }
    if (_state.pendingOp != null && _state.accumulator != null) {
      final res = _evaluateBinary();
      final value = ProgrammerEngine.parse(res.input, res.base);
      _state = res.copyWith(
        pendingOp: op,
        accumulator: value,
        error: null,
        newOperand: true,
      );
    } else {
      _state = _state.copyWith(
        accumulator: _current,
        pendingOp: op,
        newOperand: true,
        error: null,
      );
    }
    notifyListeners();
  }

  void equals() {
    if (_state.pendingOp == null || _state.accumulator == null) return;
    final res = _evaluateBinary();
    _state = res.copyWith(pendingOp: null, accumulator: null, newOperand: false);
    notifyListeners();
  }

  ProgrammerState _evaluateBinary() {
    final a = _state.accumulator!;
    final b = _current;
    try {
      final value = ProgrammerEngine.applyBinary(a, b, _state.pendingOp!, _state.wordSize);
      return _withValue(value);
    } on MathException catch (e) {
      return _state.copyWith(
        error: e.message,
        accumulator: null,
        pendingOp: null,
        newOperand: false,
      );
    }
  }

  void clear() {
    _state = const ProgrammerState();
    notifyListeners();
  }

  void clearEntry() {
    _state = _state.copyWith(input: '0', error: null);
    notifyListeners();
  }

  void backspace() {
    var text = _state.input;
    text = text.length <= 1 ? '0' : text.substring(0, text.length - 1);
    _state = _state.copyWith(input: text, error: null);
    notifyListeners();
  }

  void toggleSign() {
    _state = _withValue(-_current);
    notifyListeners();
  }

  void setBase(ProgrammerBase base) {
    if (base == _state.base) return;
    final value = _current;
    _state = _state.copyWith(base: base);
    _state = _withValue(value);
    notifyListeners();
  }

  void setWordSize(WordSize size) {
    if (size == _state.wordSize) return;
    final value = _current;
    _state = _state.copyWith(wordSize: size);
    _state = _withValue(value);
    notifyListeners();
  }

  void setSigned(bool signed) {
    if (signed == _state.signed) return;
    final value = _current;
    _state = _state.copyWith(signed: signed);
    _state = _withValue(value);
    notifyListeners();
  }
}
