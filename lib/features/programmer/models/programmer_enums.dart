/// Number base used by the programmer calculator.
enum ProgrammerBase {
  dec,
  hex,
  oct,
  bin;

  int get radix => switch (this) {
    ProgrammerBase.dec => 10,
    ProgrammerBase.hex => 16,
    ProgrammerBase.oct => 8,
    ProgrammerBase.bin => 2,
  };

  String get label => switch (this) {
    ProgrammerBase.dec => 'DEC',
    ProgrammerBase.hex => 'HEX',
    ProgrammerBase.oct => 'OCT',
    ProgrammerBase.bin => 'BIN',
  };

  String get digitLabel => switch (this) {
    ProgrammerBase.dec => '0-9',
    ProgrammerBase.hex => '0-9 A-F',
    ProgrammerBase.oct => '0-7',
    ProgrammerBase.bin => '0-1',
  };

  bool isDigitValid(String c) {
    final upper = c.toUpperCase();
    if (upper.length != 1) return false;
    final v = int.tryParse(upper, radix: 16);
    return v != null && v < radix;
  }
}

/// Word size used to truncate values.
enum WordSize {
  s8,
  s16,
  s32,
  s64;

  int get bits => switch (this) {
    WordSize.s8 => 8,
    WordSize.s16 => 16,
    WordSize.s32 => 32,
    WordSize.s64 => 64,
  };

  String get label => bits.toString();
}

/// Operations available in the programmer calculator.
enum ProgOpType {
  add,
  sub,
  mul,
  div,
  mod,
  and,
  or,
  xor,
  nand,
  nor,
  xnor,
  not,
  shl,
  shr,
  sar,
  rol,
  ror;

  String get label => switch (this) {
    ProgOpType.add => '+',
    ProgOpType.sub => '-',
    ProgOpType.mul => '×',
    ProgOpType.div => '÷',
    ProgOpType.mod => 'MOD',
    ProgOpType.and => 'AND',
    ProgOpType.or => 'OR',
    ProgOpType.xor => 'XOR',
    ProgOpType.nand => 'NAND',
    ProgOpType.nor => 'NOR',
    ProgOpType.xnor => 'XNOR',
    ProgOpType.not => 'NOT',
    ProgOpType.shl => '<<',
    ProgOpType.shr => '>>',
    ProgOpType.sar => 'SAR',
    ProgOpType.rol => 'ROL',
    ProgOpType.ror => 'ROR',
  };

  bool get isBinary => this != ProgOpType.not;

  bool get isBitwise => switch (this) {
    ProgOpType.and ||
    ProgOpType.or ||
    ProgOpType.xor ||
    ProgOpType.nand ||
    ProgOpType.nor ||
    ProgOpType.xnor ||
    ProgOpType.not ||
    ProgOpType.shl ||
    ProgOpType.shr ||
    ProgOpType.sar ||
    ProgOpType.rol ||
    ProgOpType.ror => true,
    _ => false,
  };
}
