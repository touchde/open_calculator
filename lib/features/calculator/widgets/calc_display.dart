import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../../core/utils/latex_renderer.dart';
import '../../../presentation/app_theme.dart';
import '../models/calculator_state.dart';

/// Display showing the LaTeX-rendered expression and the live result.
class CalcDisplay extends StatelessWidget {
  final CalculatorState state;
  final String liveResult;

  const CalcDisplay({
    super.key,
    required this.state,
    required this.liveResult,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = state.error != null;
    final latex = LatexRenderer.toLatex(state.expression);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            reverse: true,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: latex.isEmpty
                ? const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Open Calculator',
                      style: TextStyle(
                        color: AppColors.textFaint,
                        fontSize: 16,
                      ),
                    ),
                  )
                : Align(
                    alignment: Alignment.centerRight,
                    child: Math.tex(
                      latex,
                      mathStyle: MathStyle.display,
                      textStyle: const TextStyle(
                        fontSize: 28,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                hasError ? state.error! : liveResult,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: hasError ? 24 : 46,
                  fontWeight: FontWeight.w600,
                  color: hasError
                      ? AppColors.danger
                      : (liveResult.isEmpty
                          ? AppColors.textFaint
                          : AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
