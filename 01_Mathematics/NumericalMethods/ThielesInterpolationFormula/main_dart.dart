// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
import 'dart:math';

double Function(double) thieleInterpolator(List<double> x, List<double> y) {
  final n = y.length;
  final rho = [for (int i = 0; i < n; i++) List<double>.filled(n - i, y[i])];
  for (int i = 0; i < n - 1; i++) {
    rho[i][1] = (x[i] - x[i + 1]) / (rho[i][0] - rho[i + 1][0]);
  }
  for (int i = 2; i < n; i++) {
    for (int j = 0; j < n - i; j++) {
      rho[j][i] = (x[j] - x[j + i]) / (rho[j][i - 1] - rho[j + 1][i - 1]) +
          rho[j + 1][i - 2];
    }
  }
  final rho0 = rho[0];

  double interpolate(double xin) {
    double a = 0.0;
    for (int i = n - 1; i > 1; i--) {
      a = (xin - x[i - 1]) / (rho0[i] - rho0[i - 2] + a);
    }
    return y[0] + (xin - x[0]) / (rho0[1] + a);
  }

  return interpolate;
}

void main() {
  // task 1: build 32 row trig table
  final xVal = [for (int i = 0; i < 32; i++) i * 0.05];
  final tSin = [for (final x in xVal) sin(x)];
  final tCos = [for (final x in xVal) cos(x)];
  final tTan = [for (final x in xVal) tan(x)];

  // task 2: define inverses
  final iSin = thieleInterpolator(tSin, xVal);
  final iCos = thieleInterpolator(tCos, xVal);
  final iTan = thieleInterpolator(tTan, xVal);

  // task 3: demonstrate identities
  print((6 * iSin(0.5)).toStringAsFixed(10));
  print((3 * iCos(0.5)).toStringAsFixed(10));
  print((4 * iTan(1.0)).toStringAsFixed(10));
}
