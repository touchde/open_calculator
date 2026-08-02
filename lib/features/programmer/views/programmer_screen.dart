import 'package:flutter/material.dart';

import '../../../presentation/app_theme.dart';
import '../../calculator/widgets/calc_key.dart';
import '../models/programmer_enums.dart';
import '../services/programmer_engine.dart';
import '../viewmodels/programmer_viewmodel.dart';

/// Programmer calculator: base conversion + bitwise operations.
class ProgrammerScreen extends StatefulWidget {
  const ProgrammerScreen({super.key});

  @override
  State<ProgrammerScreen> createState() => _ProgrammerScreenState();
}

class _ProgrammerScreenState extends State<ProgrammerScreen> {
  final ProgrammerViewModel _vm = ProgrammerViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  static const _bases = ProgrammerBase.values;
  static const _sizes = WordSize.values;

  static const _arithmeticOps = [
    ProgOpType.add,
    ProgOpType.sub,
    ProgOpType.mul,
    ProgOpType.div,
    ProgOpType.mod,
  ];

  static const _bitwiseOps = [
    ProgOpType.and,
    ProgOpType.or,
    ProgOpType.xor,
    ProgOpType.not,
    ProgOpType.nand,
    ProgOpType.nor,
    ProgOpType.xnor,
    ProgOpType.shl,
    ProgOpType.shr,
    ProgOpType.sar,
    ProgOpType.rol,
    ProgOpType.ror,
  ];

  String _digitsFor(ProgrammerBase base) {
    final count = switch (base) {
      ProgrammerBase.bin => 2,
      ProgrammerBase.oct => 8,
      ProgrammerBase.dec => 10,
      ProgrammerBase.hex => 16,
    };
    return ProgrammerEngine.hexDigits.substring(0, count);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final s = _vm.state;
          return Column(
            children: [
              _buildHeader(s),
              _buildBaseRow(s),
              _buildDisplay(s),
              const Divider(height: 1),
              Expanded(child: _buildKeypad(s)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(ProgrammerState s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          const Text(
            'WORD',
            style: TextStyle(
              color: AppColors.textFaint,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          for (final size in _sizes)
            ChoiceChip(
              label: Text(size.label),
              selected: s.wordSize == size,
              onSelected: (_) => _vm.setWordSize(size),
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.accentDim,
              labelStyle: TextStyle(
                color: s.wordSize == size
                    ? AppColors.accent
                    : AppColors.textSecondary,
              ),
              side: const BorderSide(color: AppColors.border),
            ),
        ],
      ),
    );
  }

  Widget _buildBaseRow(ProgrammerState s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Row(
        children: [
          for (final base in _bases)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: OutlinedButton(
                  onPressed: () => _vm.setBase(base),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: s.base == base
                        ? AppColors.accentDim
                        : AppColors.surface,
                    foregroundColor: s.base == base
                        ? AppColors.accent
                        : AppColors.textSecondary,
                    side: BorderSide(
                      color: s.base == base
                          ? AppColors.accent
                          : AppColors.border,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    base.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SGN',
                  style: TextStyle(
                    color: s.signed ? AppColors.accent : AppColors.textFaint,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Switch(
                  value: s.signed,
                  activeThumbColor: AppColors.accent,
                  activeTrackColor: AppColors.accentDim,
                  onChanged: _vm.setSigned,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay(ProgrammerState s) {
    final value = _currentValue(s);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (s.error != null)
            Text(
              s.error!,
              style: const TextStyle(color: AppColors.danger, fontSize: 14),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              s.input,
              maxLines: 1,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 40,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          for (final base in _bases) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 52,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    base.label,
                    style: const TextStyle(
                      color: AppColors.textFaint,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    ProgrammerEngine.format(
                      value,
                      base: base,
                      size: s.wordSize,
                      signed: s.signed,
                    ),
                    style: TextStyle(
                      color: base == s.base
                          ? AppColors.accent
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
          ],
        ],
      ),
    );
  }

  BigInt _currentValue(ProgrammerState s) {
    try {
      return ProgrammerEngine.parse(s.input, s.base);
    } catch (_) {
      return BigInt.zero;
    }
  }

  Widget _buildKeypad(ProgrammerState s) {
    final digits = _digitsFor(s.base);
    final digitRows = <List<String>>[];
    for (var i = 0; i < digits.length; i += 4) {
      digitRows.add(digits.substring(
        i,
        i + 4 > digits.length ? digits.length : i + 4,
      ).split(''));
    }
    if (digitRows.isEmpty) digitRows.add(const []);
    // Pad the final row with handy action keys.
    final actions = ['±', '⌫', 'CE'];
    var a = 0;
    while (digitRows.last.length < 4 && a < actions.length) {
      digitRows.last.add(actions[a]);
      a++;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      for (final row in digitRows)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                for (final key in row)
                                  Expanded(child: _digitKey(s, key)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    children: [
                      for (final op in _arithmeticOps)
                        CalcKey(
                          label: op.label,
                          kind: op.isBitwise
                              ? CalcKeyKind.function
                              : CalcKeyKind.operator,
                          onPressed: () => _vm.enterOperator(op),
                        ),
                      for (final op in _bitwiseOps)
                        CalcKey(
                          label: op.label,
                          kind: CalcKeyKind.function,
                          onPressed: () => _vm.enterOperator(op),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CalcKey(
                  label: 'C',
                  kind: CalcKeyKind.action,
                  onPressed: _vm.clear,
                ),
              ),
              Expanded(
                child: CalcKey(
                  label: '±',
                  kind: CalcKeyKind.action,
                  onPressed: _vm.toggleSign,
                ),
              ),
              Expanded(
                child: CalcKey(
                  label: '⌫',
                  kind: CalcKeyKind.action,
                  onPressed: _vm.backspace,
                ),
              ),
              Expanded(
                child: CalcKey(
                  label: 'CE',
                  kind: CalcKeyKind.action,
                  onPressed: _vm.clearEntry,
                ),
              ),
              Expanded(
                flex: 2,
                child: CalcKey(
                  label: '=',
                  kind: CalcKeyKind.equals,
                  onPressed: _vm.equals,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _digitKey(ProgrammerState s, String key) {
    void Function() onPressed;
    CalcKeyKind kind;
    if (key == '±') {
      onPressed = _vm.toggleSign;
      kind = CalcKeyKind.action;
    } else if (key == '⌫') {
      onPressed = _vm.backspace;
      kind = CalcKeyKind.action;
    } else if (key == 'CE') {
      onPressed = _vm.clearEntry;
      kind = CalcKeyKind.action;
    } else {
      onPressed = () => _vm.enterDigit(key);
      kind = CalcKeyKind.digit;
    }
    return CalcKey(label: key, kind: kind, onPressed: onPressed);
  }
}
