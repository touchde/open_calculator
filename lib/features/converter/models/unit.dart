/// A convertible unit within a category.
///
/// Conversion to the category's base unit is `value * factor + offset`;
/// conversion from base is `(value - offset) / factor`. Affine scales such as
/// temperature use a non-zero [offset].
class Unit {
  final String name;
  final String symbol;
  final String category;
  final double factor;
  final double offset;

  const Unit(this.name, this.symbol, this.category, this.factor, [this.offset = 0]);

  double toBase(double v) => v * factor + offset;

  double fromBase(double v) => (v - offset) / factor;

  @override
  String toString() => '$name ($symbol)';
}
