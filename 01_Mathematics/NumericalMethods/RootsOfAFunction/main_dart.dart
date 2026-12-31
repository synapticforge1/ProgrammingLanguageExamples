// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one; findRoots tests for a zero or a change of sign instead of |f(x)| < epsilon.
double fn(double x) => x * x * x - 3 * x * x + 2 * x;

Iterable<double> findRoots(double Function(double) f, double start, double stop, double step) sync* {
  var sign = f(start) > 0;
  for (double x = start; x <= stop; x = x + step) {
    final value = f(x);
    if (value == 0 || (value > 0) != sign) yield x;
    sign = value > 0;
  }
}

// toStringAsExponential writes e+0; the shared output has at least two exponent digits (e+00)
String exp(double x) =>
    x.toStringAsExponential(6).replaceFirstMapped(RegExp(r'([+-])(\d)$'), (m) => '${m[1]}0${m[2]}');

void main() {
  for (final x in findRoots(fn, -1.0, 3.0, 0.001)) {
    print('Root found ${fn(x) == 0 ? "at" : "near"} ${exp(x)}');
  }
}
