// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

double aitken(double Function(double) f, double p0) {
  final p1 = f(p0);
  final p2 = f(p1);
  final p1m0 = p1 - p0;
  return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0);
}

double steffensenAitken(double Function(double) f, double pinit, double tol, int maxiter) {
  var p0 = pinit;
  var p = aitken(f, p0);
  var iter = 1;
  while ((p - p0).abs() > tol && iter < maxiter) {
    p0 = p;
    p = aitken(f, p0);
    ++iter;
  }
  if ((p - p0).abs() > tol) return double.nan;
  return p;
}

double deCasteljau(double c0, double c1, double c2, double t) {
  final s = 1.0 - t;
  final c01 = s * c0 + t * c1;
  final c12 = s * c1 + t * c2;
  return s * c01 + t * c12;
}

double xConvexLeftParabola(double t) => deCasteljau(2.0, -8.0, 2.0, t);

double yConvexRightParabola(double t) => deCasteljau(1.0, 2.0, 3.0, t);

double implicitEquation(double x, double y) => 5.0 * x * x + y - 5.0;

double f(double t) => implicitEquation(xConvexLeftParabola(t), yConvexRightParabola(t)) + t;

void main() {
  var t0 = 0.0;
  for (var i = 0; i < 11; ++i) {
    stdout.write('t0 = ${t0.toStringAsFixed(1)} : ');
    final t = steffensenAitken(f, t0, 0.00000001, 1000);
    if (t.isNaN) {
      print('no answer');
    } else {
      final x = xConvexLeftParabola(t);
      final y = yConvexRightParabola(t);
      if (implicitEquation(x, y).abs() <= 0.000001) {
        print('intersection at (${x.toStringAsFixed(10)}, ${y.toStringAsFixed(10)})');
      } else {
        print('spurious solution');
      }
    }
    t0 += 0.1;
  }
}
