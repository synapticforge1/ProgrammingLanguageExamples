// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
import 'dart:math';

class Trit {
  final int v;
  const Trit._(this.v);
  static const falseT = Trit._(-1);
  static const maybeT = Trit._(0);
  static const trueT = Trit._(1);

  Trit operator ~() => Trit._(-v);
  Trit operator &(Trit o) => Trit._(min(v, o.v));
  Trit operator |(Trit o) => Trit._(max(v, o.v));
  // exclusive-or: the negation of equivalence (the product)
  Trit operator ^(Trit o) => Trit._(-(v * o.v));

  // the operand form pads TRUE to five columns, as the other languages print it
  String pad() => v == 1 ? 'TRUE ' : toString();

  @override
  String toString() => v == 1 ? 'TRUE' : (v == -1 ? 'FALSE' : 'MAYBE');
}

void main() {
  final values = [Trit.falseT, Trit.trueT, Trit.maybeT];

  print('\nTrit logical inverse, \'~\'');
  for (final a in values) {
    print('  ~${a.pad()} = ${~a}');
  }

  print('\nTrit logical and, \'&\'');
  for (final a in values) {
    for (final b in values) {
      print('  ${a.pad()} & ${b.pad()} = ${a & b}');
    }
  }

  print('\nTrit logical or, \'|\'');
  for (final a in values) {
    for (final b in values) {
      print('  ${a.pad()} | ${b.pad()} = ${a | b}');
    }
  }

  print('\nTrit logical exclusive-or, \'^\'');
  for (final a in values) {
    for (final b in values) {
      print('  ${a.pad()} ^ ${b.pad()} = ${a ^ b}');
    }
  }
}
