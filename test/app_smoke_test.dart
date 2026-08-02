import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/features/calculator/widgets/calc_key.dart';
import 'package:open_calculator/main.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OpenCalculatorApp());
    await tester.pump();
  }

  Future<void> goToTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
  }

  /// Taps a calculator key by label, matching a [CalcKey] specifically so the
  /// label isn't confused with display text.
  Future<void> tapKey(WidgetTester tester, String label) async {
    final key = find.ancestor(
      of: find.text(label),
      matching: find.byType(CalcKey),
    ).first;
    await tester.tap(key);
    await tester.pump();
  }

  Future<void> selectCategory(WidgetTester tester, String name) async {
    final chip = find.text(name);
    final catScrollable = find
        .ancestor(
          of: find.byType(ChoiceChip).first,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(chip, 100, scrollable: catScrollable);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump();
  }

  testWidgets('calculator screen renders without overflow', (tester) async {
    await pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);

    for (final key in ['7', '8', '9', '×', '4', '5', '6', '−', '1', '2', '3', '+']) {
      await tapKey(tester, key);
    }
    await tapKey(tester, '=');
    expect(tester.takeException(), isNull);
  });

  testWidgets('scientific mode renders without overflow', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Scientific'));
    await tester.pump();
    for (final key in ['sin', 'cos', 'tan', 'x^y', 'log', '7', '2', ')', '=']) {
      await tapKey(tester, key);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('programmer screen renders without overflow', (tester) async {
    await pumpApp(tester);
    await goToTab(tester, 'Programmer');

    for (final d in ['1', '0', '1', '0']) {
      await tapKey(tester, d);
    }
    await tapKey(tester, 'AND');
    await tapKey(tester, '5');
    await tapKey(tester, '=');

    await tester.tap(find.widgetWithText(OutlinedButton, 'HEX'));
    await tester.pump();
    await tapKey(tester, 'A');

    expect(tester.takeException(), isNull);
  });

  testWidgets('converter screen converts and switches category', (tester) async {
    await pumpApp(tester);
    await goToTab(tester, 'Converter');

    await tester.enterText(find.byType(TextField), '1000');
    await tester.pump();
    expect(find.text('100'), findsOneWidget);

    await selectCategory(tester, 'Temperature');
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();
    expect(find.text('212'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('small screens do not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OpenCalculatorApp());
    await tester.pump();

    await tester.tap(find.text('Scientific'));
    await tester.pump();
    for (final key in ['sin', '7', '+', '5', ')', '=']) {
      await tapKey(tester, key);
    }

    await goToTab(tester, 'Programmer');
    await tester.tap(find.widgetWithText(OutlinedButton, 'HEX'));
    await tester.pump();
    await tapKey(tester, 'A');

    await goToTab(tester, 'Converter');
    await tester.enterText(find.byType(TextField), '1000');
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('converter currency conversion', (tester) async {
    await pumpApp(tester);
    await goToTab(tester, 'Converter');

    await selectCategory(tester, 'Currency');
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();
    expect(find.text('92'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
