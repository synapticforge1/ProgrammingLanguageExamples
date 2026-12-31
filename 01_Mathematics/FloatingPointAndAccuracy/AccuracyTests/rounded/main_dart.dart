// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// roundToDouble() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
import 'dart:math';

/// Dart's math library has ln10 but no log10.
double log10(double x) => log(x) / ln10;

double sciround(double value, int sigfigs) {
  if (value == 0) return 0;
  final sign = value < 0 ? -1 : 1;
  final absValue = value.abs();
  final exponent = (log10(absValue) + 1).floor();
  final sigfigp1 = (absValue * pow(10.0, sigfigs - exponent + 1)).truncate() -
      (absValue * pow(10.0, sigfigs - exponent)).truncate() * 10;
  final sigfig = (absValue * pow(10.0, sigfigs - exponent)).truncate() -
      (absValue * pow(10.0, sigfigs - exponent - 1)).truncate() * 10;
  final wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
      ? (absValue * pow(10.0, sigfigs - exponent)).floorToDouble()
      : (absValue * pow(10.0, sigfigs - exponent)).roundToDouble();
  return sign * wholenumber / pow(10.0, sigfigs - exponent);
}

void main() {
  const digt = 10;
  const numerators = [
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, //
    56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
  ];
  for (final num in numerators) {
    print(sciround(num / 9.0, digt));
    if (num <= 18) print(sciround(num / 7.0, digt));
  }
}
