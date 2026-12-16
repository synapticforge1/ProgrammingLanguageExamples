// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double's toString is Python's float repr here (shortest text, ".0" on whole numbers).
import 'dart:math';

void main() {
  var a = <double>[];
  final b = <String, double Function(double, double)>{
    '+': (x, y) => y + x,
    '-': (x, y) => y - x,
    '*': (x, y) => y * x,
    '/': (x, y) => y / x,
    '^': (x, y) => pow(y, x).toDouble(),
  };
  for (final c in '3 4 2 * 1 5 - 2 3 ^ ^ / +'.split(' ')) {
    if (b.containsKey(c)) {
      final x = a.removeLast();
      final y = a.removeLast();
      a.add(b[c]!(x, y));
    } else {
      a.add(double.parse(c));
    }
    print('$c $a');
  }
}
