// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit
// (toStringAsPrecision rounds a tie up, so a tie is found from the 21-digit expansion and truncated when the 14th digit is even);
// an integral result prints without ".0"
String g14(double x) {
  final e = x.toStringAsExponential(20); // d.ddd...e+n with 21 digits
  final ePos = e.indexOf('e');
  final digits = e[0] + e.substring(2, ePos);
  double r;
  if (digits[14] == '5' && RegExp(r'^0*$').hasMatch(digits.substring(15)) && int.parse(digits[13]) % 2 == 0) {
    r = double.parse(digits[0] + '.' + digits.substring(1, 14) + e.substring(ePos));
  } else {
    r = double.parse(x.toStringAsPrecision(14));
  }
  return r == r.truncateToDouble() ? r.toInt().toString() : r.toString();
}

double radians(double d) => d * (pi / 180);
double degrees(double r) => r * (180 / pi);

void main() {
  final rad = pi / 4, deg = 45.0;
  print('Sine: ${g14(sin(rad))} ${g14(sin(radians(deg)))}');
  print('Cosine: ${g14(cos(rad))} ${g14(cos(radians(deg)))}');
  print('Tangent: ${g14(tan(rad))} ${g14(tan(radians(deg)))}');
  final arcsine = asin(sin(rad));
  print('Arcsine: ${g14(arcsine)} ${g14(degrees(arcsine))}');
  final arccosine = acos(cos(rad));
  print('Arccosine: ${g14(arccosine)} ${g14(degrees(arccosine))}');
  final arctangent = atan(tan(rad));
  print('Arctangent: ${g14(arctangent)} ${g14(degrees(arctangent))}');
}
