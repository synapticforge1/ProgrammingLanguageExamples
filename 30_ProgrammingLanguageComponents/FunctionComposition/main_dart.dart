// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

// compose (<<<) :: (b -> c) -> (a -> b) -> a -> c
// Right to left function composition.
double Function(double) compose(double Function(double) g, double Function(double) f) =>
    (x) => g(f(x));

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit
// (toStringAsPrecision rounds a tie up, so a tie is found from the 21-digit expansion and truncated when the 14th digit is even)
double r14(double x) {
  final e = x.toStringAsExponential(20); // d.ddd...e+n with 21 digits
  final ePos = e.indexOf('e');
  final digits = e[0] + e.substring(2, ePos);
  if (digits[14] == '5' && RegExp(r'^0*$').hasMatch(digits.substring(15)) && int.parse(digits[13]) % 2 == 0) {
    return double.parse(digits[0] + '.' + digits.substring(1, 14) + e.substring(ePos));
  }
  return double.parse(x.toStringAsPrecision(14));
}

void main() {
  final fs = [
    compose(sin, asin),
    compose(cos, acos),
    compose((x) => pow(x, 3.0).toDouble(), (x) => pow(x, 1 / 3.0).toDouble()),
  ];
  print('[${fs.map((f) => r14(f(0.5))).join(', ')}]');
}
