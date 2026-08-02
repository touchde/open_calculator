import '../models/unit.dart';

/// A category of units and its members.
class UnitCategory {
  final String id;
  final String name;
  final String icon;
  final List<Unit> units;

  const UnitCategory(this.id, this.name, this.icon, this.units);
}

/// Static catalogue of unit categories used by the converter.
class UnitCatalog {
  UnitCatalog._();

  static const List<UnitCategory> categories = [
    UnitCategory('length', 'Length', '📏', [
      Unit('Millimetre', 'mm', 'length', 0.001),
      Unit('Centimetre', 'cm', 'length', 0.01),
      Unit('Metre', 'm', 'length', 1),
      Unit('Kilometre', 'km', 'length', 1000),
      Unit('Inch', 'in', 'length', 0.0254),
      Unit('Foot', 'ft', 'length', 0.3048),
      Unit('Yard', 'yd', 'length', 0.9144),
      Unit('Mile', 'mi', 'length', 1609.344),
      Unit('Nautical mile', 'nmi', 'length', 1852),
    ]),
    UnitCategory('mass', 'Mass', '⚖️', [
      Unit('Milligram', 'mg', 'mass', 0.000001),
      Unit('Gram', 'g', 'mass', 0.001),
      Unit('Kilogram', 'kg', 'mass', 1),
      Unit('Tonne', 't', 'mass', 1000),
      Unit('Ounce', 'oz', 'mass', 0.028349523125),
      Unit('Pound', 'lb', 'mass', 0.45359237),
      Unit('Stone', 'st', 'mass', 6.35029318),
    ]),
    UnitCategory('temperature', 'Temperature', '🌡️', [
      Unit('Celsius', '°C', 'temperature', 1, 0),
      Unit('Fahrenheit', '°F', 'temperature', 5 / 9, -160 / 9),
      Unit('Kelvin', 'K', 'temperature', 1, -273.15),
    ]),
    UnitCategory('area', 'Area', '⬛', [
      Unit('Square millimetre', 'mm²', 'area', 0.000001),
      Unit('Square centimetre', 'cm²', 'area', 0.0001),
      Unit('Square metre', 'm²', 'area', 1),
      Unit('Hectare', 'ha', 'area', 10000),
      Unit('Square kilometre', 'km²', 'area', 1000000),
      Unit('Square inch', 'in²', 'area', 0.00064516),
      Unit('Square foot', 'ft²', 'area', 0.09290304),
      Unit('Acre', 'ac', 'area', 4046.8564224),
    ]),
    UnitCategory('volume', 'Volume', '🧪', [
      Unit('Millilitre', 'mL', 'volume', 0.001),
      Unit('Litre', 'L', 'volume', 1),
      Unit('Cubic metre', 'm³', 'volume', 1000),
      Unit('Teaspoon', 'tsp', 'volume', 0.00492892159375),
      Unit('Tablespoon', 'tbsp', 'volume', 0.01478676478125),
      Unit('Fluid ounce (US)', 'fl oz', 'volume', 0.0295735295625),
      Unit('Cup', 'cup', 'volume', 0.2365882365),
      Unit('Pint (US)', 'pt', 'volume', 0.473176473),
      Unit('Quart (US)', 'qt', 'volume', 0.946352946),
      Unit('Gallon (US)', 'gal', 'volume', 3.785411784),
    ]),
    UnitCategory('speed', 'Speed', '🚀', [
      Unit('Metre/second', 'm/s', 'speed', 1),
      Unit('Kilometre/hour', 'km/h', 'speed', 1 / 3.6),
      Unit('Mile/hour', 'mph', 'speed', 0.44704),
      Unit('Foot/second', 'ft/s', 'speed', 0.3048),
      Unit('Knot', 'kn', 'speed', 0.5144444444444445),
    ]),
    UnitCategory('time', 'Time', '⏱️', [
      Unit('Millisecond', 'ms', 'time', 0.001),
      Unit('Second', 's', 'time', 1),
      Unit('Minute', 'min', 'time', 60),
      Unit('Hour', 'h', 'time', 3600),
      Unit('Day', 'd', 'time', 86400),
      Unit('Week', 'wk', 'time', 604800),
      Unit('Year', 'yr', 'time', 31557600),
    ]),
    UnitCategory('data', 'Data', '💾', [
      Unit('Bit', 'bit', 'data', 1 / 8),
      Unit('Byte', 'B', 'data', 1),
      Unit('Kilobyte', 'KB', 'data', 1000),
      Unit('Megabyte', 'MB', 'data', 1000000),
      Unit('Gigabyte', 'GB', 'data', 1000000000),
      Unit('Terabyte', 'TB', 'data', 1000000000000),
      Unit('Kibibyte', 'KiB', 'data', 1024),
      Unit('Mebibyte', 'MiB', 'data', 1048576),
      Unit('Gibibyte', 'GiB', 'data', 1073741824),
      Unit('Tebibyte', 'TiB', 'data', 1099511627776),
    ]),
    UnitCategory('energy', 'Energy', '⚡', [
      Unit('Joule', 'J', 'energy', 1),
      Unit('Kilojoule', 'kJ', 'energy', 1000),
      Unit('Calorie', 'cal', 'energy', 4.184),
      Unit('Kilocalorie', 'kcal', 'energy', 4184),
      Unit('Watt-hour', 'Wh', 'energy', 3600),
      Unit('Kilowatt-hour', 'kWh', 'energy', 3600000),
      Unit('BTU', 'BTU', 'energy', 1055.05585262),
    ]),
    UnitCategory('power', 'Power', '🔌', [
      Unit('Watt', 'W', 'power', 1),
      Unit('Kilowatt', 'kW', 'power', 1000),
      Unit('Megawatt', 'MW', 'power', 1000000),
      Unit('Horsepower', 'hp', 'power', 745.6998715822702),
      Unit('BTU/hour', 'BTU/h', 'power', 0.2930710701722222),
    ]),
    UnitCategory('pressure', 'Pressure', '🎈', [
      Unit('Pascal', 'Pa', 'pressure', 1),
      Unit('Kilopascal', 'kPa', 'pressure', 1000),
      Unit('Megapascal', 'MPa', 'pressure', 1000000),
      Unit('Bar', 'bar', 'pressure', 100000),
      Unit('Atmosphere', 'atm', 'pressure', 101325),
      Unit('psi', 'psi', 'pressure', 6894.757293168361),
      Unit('mmHg', 'mmHg', 'pressure', 133.322387415),
    ]),
    UnitCategory('angle', 'Angle', '📐', [
      Unit('Degree', '°', 'angle', 1),
      Unit('Radian', 'rad', 'angle', 180 / 3.141592653589793),
      Unit('Gradian', 'grad', 'angle', 0.9),
      Unit('Arcminute', "′", 'angle', 1 / 60),
      Unit('Arcsecond', '″', 'angle', 1 / 3600),
      Unit('Turn', 'tr', 'angle', 360),
    ]),
    UnitCategory('frequency', 'Frequency', '📶', [
      Unit('Hertz', 'Hz', 'frequency', 1),
      Unit('Kilohertz', 'kHz', 'frequency', 1000),
      Unit('Megahertz', 'MHz', 'frequency', 1000000),
      Unit('Gigahertz', 'GHz', 'frequency', 1000000000),
    ]),
  ];

  static List<UnitCategory> get all => categories;

  static UnitCategory categoryById(String id) =>
      categories.firstWhere((c) => c.id == id);

  static Unit unitBySymbol(String symbol) {
    for (final c in categories) {
      for (final u in c.units) {
        if (u.symbol == symbol) return u;
      }
    }
    throw ArgumentError('Unknown unit symbol $symbol');
  }
}
