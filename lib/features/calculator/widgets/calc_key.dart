import 'package:flutter/material.dart';

import '../../../presentation/app_theme.dart';

enum CalcKeyKind {
  digit,
  operator,
  function,
  action,
  equals,
}

/// A single calculator keypad button.
///
/// Sizing is controlled by the parent (typically wrap in [Expanded] inside a
/// [Row]/[Column], or let a [GridView] cell size it).
class CalcKey extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final CalcKeyKind kind;

  const CalcKey({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = CalcKeyKind.digit,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, bold, size) = switch (kind) {
      CalcKeyKind.digit => (AppColors.surface, AppColors.textPrimary, false, 22.0),
      CalcKeyKind.function => (AppColors.surfaceHigh, AppColors.accent, false, 18.0),
      CalcKeyKind.operator => (AppColors.surfaceHigh, AppColors.operator, true, 22.0),
      CalcKeyKind.action => (AppColors.surfaceHigh, AppColors.textSecondary, false, 18.0),
      CalcKeyKind.equals => (AppColors.accent, Colors.white, true, 26.0),
    };

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: kind == CalcKeyKind.equals
                ? AppColors.accent
                : AppColors.border,
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          splashColor: AppColors.accentDim.withValues(alpha: 0.5),
          highlightColor: Colors.white.withValues(alpha: 0.06),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: size,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
