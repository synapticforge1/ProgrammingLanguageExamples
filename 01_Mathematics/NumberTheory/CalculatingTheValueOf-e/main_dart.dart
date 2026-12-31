// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and math.e, each rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import 'dart:math' as math;

// 14 significant digits (D74; these values are never exact ties), shortest form
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

void main() {
  const double EPSILON = 1.0e-15;
  double fact = 1;
  double e = 2.0, e0;
  int n = 2;
  do {
    e0 = e;
    fact *= n++;
    e += 1.0 / fact;
  } while ((e-e0).abs() >= EPSILON);
  print('Computed e = ${fmt(e)}');
  print('Real e = ${fmt(math.e)}');
}
