// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

// lcoef[n][i]: coefficient of x^i in the Legendre polynomial of degree n
List<List<double>> legeCoef(int N) {
  final lcoef = List.generate(N + 1, (_) => List.filled(N + 1, 0.0));
  lcoef[0][0] = lcoef[1][1] = 1;
  for (var n = 2; n <= N; n++) {
    lcoef[n][0] = -(n - 1) * lcoef[n - 2][0] / n;
    for (var i = 1; i <= n; i++) {
      lcoef[n][i] = ((2 * n - 1) * lcoef[n - 1][i - 1] - (n - 1) * lcoef[n - 2][i]) / n;
    }
  }
  return lcoef;
}

double legeEval(List<List<double>> lcoef, int n, double x) {
  var s = lcoef[n][n];
  for (var i = n; i > 0; i--) {
    s = s * x + lcoef[n][i - 1];
  }
  return s;
}

double legeDiff(List<List<double>> lcoef, int n, double x) =>
    n * (x * legeEval(lcoef, n, x) - legeEval(lcoef, n - 1, x)) / (x * x - 1);

(List<double>, List<double>) legeRoots(int N) {
  final lcoef = legeCoef(N);
  final lroots = <double>[], weight = <double>[];
  for (var i = 1; i <= N; i++) {
    var x = cos(pi * (i - 0.25) / (N + 0.5));
    double x1;
    // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
    do {
      x1 = x;
      x -= legeEval(lcoef, N, x) / legeDiff(lcoef, N, x);
    } while ((x - x1).abs() > 1e-14);
    lroots.add(x);

    x1 = legeDiff(lcoef, N, x);
    weight.add(2 / ((1 - x * x) * x1 * x1));
  }
  return (lroots, weight);
}

double legeInte(double Function(double) f, double a, double b, int N) {
  final (lroots, weight) = legeRoots(N);
  final c1 = (b - a) / 2, c2 = (b + a) / 2;
  var sum = 0.0;
  for (var i = 0; i < N; i++) {
    sum += weight[i] * f(c1 * lroots[i] + c2);
  }
  return c1 * sum;
}

void main() {
  for (var n = 3; n <= 9; n++) {
    // 10 significant digits; reading the text back drops the trailing zeros
    print('$n   ${double.parse(legeInte(exp, -3, 3, n).toStringAsPrecision(10))}');
  }
}
