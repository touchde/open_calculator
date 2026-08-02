import 'package:flutter/material.dart';

import '../../../core/math/angle_mode.dart';
import '../../../presentation/app_theme.dart';
import '../models/calculator_state.dart';
import '../viewmodels/calculator_viewmodel.dart';
import '../widgets/calc_display.dart';
import '../widgets/calc_key.dart';

/// The scientific / basic calculator screen.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorViewModel _vm = CalculatorViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final state = _vm.state;
          return Column(
            children: [
              _TopBar(vm: _vm, state: state),
              Flexible(
                flex: 3,
                child: CalcDisplay(
                  state: state,
                  liveResult: _vm.liveResult,
                ),
              ),
              Flexible(flex: 5, child: _buildKeypad(state.mode)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKeypad(CalcMode mode) {
    final keys = mode == CalcMode.scientific ? _sciRows : _basicRows;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
      child: Column(
        children: [
          for (var i = 0; i < keys.length; i += 5)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    for (final k in keys.sublist(
                      i,
                      (i + 5) > keys.length ? keys.length : i + 5,
                    ))
                      Expanded(
                        child: CalcKey(
                          label: k.label,
                          kind: k.kind,
                          onPressed: () => k.onTap(_vm),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---- key definitions -------------------------------------------------

  static void _del(CalculatorViewModel vm) => vm.backspace();
  static void _clear(CalculatorViewModel vm) => vm.clear();
  static void _square(CalculatorViewModel vm) => vm.input('^2');

  static final List<_KeySpec> _basicRows = [
    _KeySpec('AC', _clear, CalcKeyKind.action),
    _KeySpec('⌫', _del, CalcKeyKind.action),
    _KeySpec('(', _input('('), CalcKeyKind.function),
    _KeySpec(')', _input(')'), CalcKeyKind.function),
    _KeySpec('÷', _input('÷'), CalcKeyKind.operator),
    _KeySpec('7', _input('7'), CalcKeyKind.digit),
    _KeySpec('8', _input('8'), CalcKeyKind.digit),
    _KeySpec('9', _input('9'), CalcKeyKind.digit),
    _KeySpec('×', _input('×'), CalcKeyKind.operator),
    _KeySpec('√', _inputFunction('sqrt'), CalcKeyKind.function),
    _KeySpec('4', _input('4'), CalcKeyKind.digit),
    _KeySpec('5', _input('5'), CalcKeyKind.digit),
    _KeySpec('6', _input('6'), CalcKeyKind.digit),
    _KeySpec('−', _input('−'), CalcKeyKind.operator),
    _KeySpec('x²', _square, CalcKeyKind.function),
    _KeySpec('1', _input('1'), CalcKeyKind.digit),
    _KeySpec('2', _input('2'), CalcKeyKind.digit),
    _KeySpec('3', _input('3'), CalcKeyKind.digit),
    _KeySpec('+', _input('+'), CalcKeyKind.operator),
    _KeySpec('x!', _input('!'), CalcKeyKind.function),
    _KeySpec('0', _input('0'), CalcKeyKind.digit),
    _KeySpec('.', _input('.'), CalcKeyKind.digit),
    _KeySpec('π', _inputConstant('π'), CalcKeyKind.function),
    _KeySpec('e', _inputConstant('e'), CalcKeyKind.function),
    _KeySpec('=', _equals, CalcKeyKind.equals),
  ];

  static final List<_KeySpec> _sciRows = [
    _KeySpec('sin', _inputFunction('sin'), CalcKeyKind.function),
    _KeySpec('cos', _inputFunction('cos'), CalcKeyKind.function),
    _KeySpec('tan', _inputFunction('tan'), CalcKeyKind.function),
    _KeySpec('x^y', _input('^'), CalcKeyKind.function),
    _KeySpec('log', _inputFunction('log'), CalcKeyKind.function),
    _KeySpec('sinh', _inputFunction('sinh'), CalcKeyKind.function),
    _KeySpec('cosh', _inputFunction('cosh'), CalcKeyKind.function),
    _KeySpec('tanh', _inputFunction('tanh'), CalcKeyKind.function),
    _KeySpec('ln', _inputFunction('ln'), CalcKeyKind.function),
    _KeySpec('mod', _inputFunction('mod'), CalcKeyKind.function),
    _KeySpec('asin', _inputFunction('asin'), CalcKeyKind.function),
    _KeySpec('acos', _inputFunction('acos'), CalcKeyKind.function),
    _KeySpec('atan', _inputFunction('atan'), CalcKeyKind.function),
    _KeySpec('nPr', _inputFunction('npr'), CalcKeyKind.function),
    _KeySpec('nCr', _inputFunction('ncr'), CalcKeyKind.function),
    ..._basicRows,
  ];
}

_KeyAction _input(String token) => (vm) => vm.input(token);
_KeyAction _inputFunction(String name) => (vm) => vm.inputFunction(name);
_KeyAction _inputConstant(String c) => (vm) => vm.inputConstant(c);
void _equals(CalculatorViewModel vm) => vm.equals();

typedef _KeyAction = void Function(CalculatorViewModel);

class _KeySpec {
  final String label;
  final _KeyAction onTap;
  final CalcKeyKind kind;

  const _KeySpec(this.label, this.onTap, this.kind);
}

// Top bar with mode selector and angle-mode chip.
class _TopBar extends StatelessWidget {
  final CalculatorViewModel vm;
  final CalculatorState state;

  const _TopBar({required this.vm, required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton<CalcMode>(
              segments: const [
                ButtonSegment(
                  value: CalcMode.basic,
                  label: Text('Basic'),
                ),
                ButtonSegment(
                  value: CalcMode.scientific,
                  label: Text('Scientific'),
                ),
              ],
              selected: {state.mode},
              onSelectionChanged: (sel) => vm.setMode(sel.first),
              style: SegmentedButton.styleFrom(
                backgroundColor: AppColors.surface,
                selectedBackgroundColor: AppColors.accentDim,
                foregroundColor: AppColors.textSecondary,
                selectedForegroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.border),
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ActionChip(
            label: Text(
              state.angleMode.label,
              style: const TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
            onPressed: () => vm.setAngleMode(
              switch (state.angleMode) {
                AngleMode.degrees => AngleMode.radians,
                AngleMode.radians => AngleMode.gradians,
                AngleMode.gradians => AngleMode.degrees,
              },
            ),
          ),
        ],
      ),
    );
  }
}
