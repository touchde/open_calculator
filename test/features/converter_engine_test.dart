import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/core/math/math_error.dart';
import 'package:open_calculator/features/converter/models/unit.dart';
import 'package:open_calculator/features/converter/services/converter_engine.dart';
import 'package:open_calculator/features/converter/services/currency.dart';
import 'package:open_calculator/features/converter/services/unit_catalog.dart';
import 'package:open_calculator/features/converter/viewmodels/converter_viewmodel.dart';

void main() {
  group('converter engine', () {
    const engine = ConverterEngine();

    Unit cat(String id, String symbol) => UnitCatalog.categoryById(id).units.firstWhere((u) => u.symbol == symbol);

    test('factor conversions', () {
      expect(engine.convert(1, cat('mass', 'kg'), cat('mass', 'g')), 1000);
      expect(engine.convert(1000, cat('length', 'm'), cat('length', 'km')), 1);
      expect(engine.convert(2.5, cat('time', 'h'), cat('time', 'min')), 150);
      expect(engine.convert(1, cat('length', 'ft'), cat('length', 'in')), closeTo(12, 1e-9));
    });

    test('affine temperature conversions', () {
      final f = cat('temperature', '°F');
      final c = cat('temperature', '°C');
      final k = cat('temperature', 'K');
      expect(engine.convert(32, f, c), closeTo(0, 1e-9));
      expect(engine.convert(212, f, c), closeTo(100, 1e-9));
      expect(engine.convert(-40, f, c), closeTo(-40, 1e-9));
      expect(engine.convert(100, c, f), closeTo(212, 1e-9));
      expect(engine.convert(0, c, k), closeTo(273.15, 1e-9));
      expect(engine.convert(273.15, k, c), closeTo(0, 1e-9));
    });

    test('reversibility', () {
      final m = cat('length', 'm');
      final ft = cat('length', 'ft');
      final x = engine.convert(42, m, ft);
      expect(engine.convert(x, ft, m), closeTo(42, 1e-9));
    });

    test('currency conversion via USD base', () {
      final usd = CurrencyCatalog.byCode('USD')!;
      final eur = CurrencyCatalog.byCode('EUR')!;
      final jpy = CurrencyCatalog.byCode('JPY')!;
      expect(engine.convert(100, usd, eur), closeTo(92, 1e-9));
      expect(engine.convert(92, eur, usd), closeTo(100, 1e-9));
      expect(engine.convert(1, usd, jpy), closeTo(155.2, 1e-9));
      expect(engine.convert(155.2, jpy, usd), closeTo(1, 1e-9));
    });

    test('incompatible categories throw', () {
      expect(() => engine.convert(1, cat('length', 'm'), cat('mass', 'kg')),
          throwsA(isA<MathException>()));
    });

    test('format result', () {
      expect(engine.formatResult(1234.5), '1,234.5');
      expect(engine.formatResult(1000), '1,000');
      expect(engine.formatResult(-1234.5), '-1,234.5');
      expect(engine.formatResult(0.000000001), '0.000000001');
      expect(engine.formatResult(0), '0');
    });
  });

  group('unit catalog', () {
    test('covers expected categories', () {
      final ids = UnitCatalog.categories.map((c) => c.id).toList();
      expect(ids, containsAll(['length', 'mass', 'temperature', 'time', 'area', 'volume', 'speed', 'data', 'energy', 'power', 'pressure', 'angle', 'frequency']));
    });

    test('currency category comes from viewmodel', () {
      final ids = ConverterViewModel.categories.map((c) => c.id).toList();
      expect(ids, contains('currency'));
      final cur = ConverterViewModel.categories.firstWhere((c) => c.id == 'currency');
      expect(cur.units.any((u) => u.symbol == 'EUR'), isTrue);
      expect(cur.units.length, 20);
    });

    test('units are non-empty and distinct', () {
      for (final c in ConverterViewModel.categories) {
        expect(c.units, isNotEmpty, reason: c.name);
        final symbols = c.units.map((u) => u.symbol).toSet();
        expect(symbols.length, c.units.length, reason: 'duplicate symbol in ${c.name}');
      }
    });
  });

  group('currency catalog', () {
    test('contains major currencies', () {
      expect(CurrencyCatalog.currencies.map((c) => c.code), containsAll(['USD', 'EUR', 'GBP', 'JPY', 'CNY', 'KRW', 'INR', 'CAD', 'AUD', 'NGN']));
      expect(CurrencyCatalog.currencies.length, 20);
    });

    test('base currency has unit factor 1', () {
      final usd = CurrencyCatalog.byCode('USD')!;
      expect(usd.factor, 1);
    });
  });
}
