import 'package:flutter/material.dart';

import 'presentation/app_shell.dart';
import 'presentation/app_theme.dart';

void main() {
  runApp(const OpenCalculatorApp());
}

class OpenCalculatorApp extends StatelessWidget {
  const OpenCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Open Calculator',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AppShell(),
    );
  }
}
