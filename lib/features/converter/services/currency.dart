import '../models/unit.dart';

/// A currency with an exchange rate relative to USD.
class Currency {
  final String code;
  final String name;
  final String symbol;
  final double usdRate;

  const Currency(this.code, this.name, this.symbol, this.usdRate);

  Unit get asUnit => Unit('$name ($code)', code, 'currency', 1 / usdRate);
}

/// Offline reference exchange rates (1 unit of the currency per 1 USD).
///
/// These are static reference values so the app works without network access;
/// real-time rates could be layered on later.
class CurrencyCatalog {
  CurrencyCatalog._();

  static const List<Currency> currencies = [
    Currency('USD', 'US Dollar', '\$', 1),
    Currency('EUR', 'Euro', '€', 0.92),
    Currency('GBP', 'British Pound', '£', 0.79),
    Currency('JPY', 'Japanese Yen', '¥', 155.2),
    Currency('CNY', 'Chinese Yuan', '¥', 7.24),
    Currency('INR', 'Indian Rupee', '₹', 83.5),
    Currency('CAD', 'Canadian Dollar', 'C\$', 1.36),
    Currency('AUD', 'Australian Dollar', 'A\$', 1.53),
    Currency('CHF', 'Swiss Franc', 'CHF', 0.88),
    Currency('KRW', 'South Korean Won', '₩', 1378),
    Currency('BRL', 'Brazilian Real', 'R\$', 5.45),
    Currency('MXN', 'Mexican Peso', 'MX\$', 17.8),
    Currency('SGD', 'Singapore Dollar', 'S\$', 1.34),
    Currency('HKD', 'Hong Kong Dollar', 'HK\$', 7.82),
    Currency('RUB', 'Russian Ruble', '₽', 92.5),
    Currency('ZAR', 'South African Rand', 'R', 18.6),
    Currency('TRY', 'Turkish Lira', '₺', 32.4),
    Currency('SEK', 'Swedish Krona', 'kr', 10.6),
    Currency('PLN', 'Polish Zloty', 'zł', 4.02),
    Currency('NGN', 'Nigerian Naira', '₦', 1552),
  ];

  static List<Unit> get units =>
      currencies.map((c) => c.asUnit).toList(growable: false);

  static Unit? byCode(String code) {
    for (final c in currencies) {
      if (c.code == code) return c.asUnit;
    }
    return null;
  }
}
