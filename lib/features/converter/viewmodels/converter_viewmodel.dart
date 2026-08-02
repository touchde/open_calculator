import 'package:flutter/foundation.dart';

import '../models/unit.dart';
import '../services/converter_engine.dart';
import '../services/currency.dart';
import '../services/unit_catalog.dart';

/// The input shown whenever the converter is reset.
const String defaultInput = '1';

/// Immutable converter state.
class ConverterState {
  final String categoryId;
  final Unit from;
  final Unit to;
  final String input;

  const ConverterState({
    required this.categoryId,
    required this.from,
    required this.to,
    this.input = defaultInput,
  });

  ConverterState copyWith({
    String? categoryId,
    Unit? from,
    Unit? to,
    String? input,
  }) {
    return ConverterState(
      categoryId: categoryId ?? this.categoryId,
      from: from ?? this.from,
      to: to ?? this.to,
      input: input ?? this.input,
    );
  }
}

/// View model for the unit / currency converter.
class ConverterViewModel extends ChangeNotifier {
  static const _currencyId = 'currency';

  final ConverterEngine _engine = const ConverterEngine();

  late ConverterState _state;

  ConverterViewModel() {
    final first = categories.first;
    _state = ConverterState(
      categoryId: first.id,
      from: first.units.first,
      to: first.units.length > 1 ? first.units[1] : first.units.first,
    );
  }

  ConverterState get state => _state;

  /// All categories including the synthetic currency one.
  ///
  /// Cached so the [Unit] instances stay stable across rebuilds (dropdowns
  /// match selections by identity).
  static final List<UnitCategory> categories = [
    ...UnitCatalog.all,
    UnitCategory(_currencyId, 'Currency', '💱', CurrencyCatalog.units),
  ];

  String get output {
    final value = _parseInput(_state.input);
    if (value == null) return '';
    try {
      return _engine.formatResult(_engine.convert(value, _state.from, _state.to));
    } catch (_) {
      return '';
    }
  }

  static double? _parseInput(String s) {
    final clean = s.trim().replaceAll(',', '').replaceAll(' ', '');
    return double.tryParse(clean);
  }

  void selectCategory(String id) {
    if (id == _state.categoryId) return;
    final cat = categories.firstWhere((c) => c.id == id);
    _state = ConverterState(
      categoryId: id,
      from: cat.units.first,
      to: cat.units.length > 1 ? cat.units[1] : cat.units.first,
      input: _state.input,
    );
    notifyListeners();
  }

  void selectFrom(Unit? unit) {
    if (unit == null || unit.category != _state.from.category) return;
    _state = _state.copyWith(from: unit);
    notifyListeners();
  }

  void selectTo(Unit? unit) {
    if (unit == null || unit.category != _state.to.category) return;
    _state = _state.copyWith(to: unit);
    notifyListeners();
  }

  void swap() {
    _state = _state.copyWith(from: _state.to, to: _state.from);
    notifyListeners();
  }

  void setInput(String input) {
    _state = _state.copyWith(input: input);
    notifyListeners();
  }

  void clear() {
    _state = _state.copyWith(input: defaultInput);
    notifyListeners();
  }
}
