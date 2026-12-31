// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
import 'dart:math';

double testFunc(double x) => cos(x);

double mapper(double x, double minX, double maxX, double minTo, double maxTo) {
  return (x - minX) / (maxX - minX) * (maxTo - minTo) + minTo;
}

List<double> chebCoef(
    double Function(double) func, int n, double min, double max) {
  final coef = List<double>.filled(n, 0.0);
  for (int i = 0; i < n; i++) {
    // Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
    final node = cos(pi * (i + 0.5) / n);
    final f = func(mapper(node, -1, 1, min, max)) * 2 / n;
    for (int j = 0; j < n; j++) {
      coef[j] += f * cos(pi * j * (i + 0.5) / n);
    }
  }
  return coef;
}

double chebApprox(double x, int n, double min, double max, List<double> coef) {
  final xMapped = mapper(x, min, max, -1, 1);
  if (n == 0) return 0;
  if (n == 1) return coef[0] / 2;

  double p0 = 1.0; // T_0(x)
  double p1 = xMapped; // T_1(x)
  double res = coef[0] / 2 + coef[1] * p1;

  final twoX = 2 * xMapped;
  for (int i = 2; i < n; i++) {
    final p2 = twoX * p1 - p0;
    res += coef[i] * p2;
    p0 = p1;
    p1 = p2;
  }
  return res;
}

void main() {
  const n = 10;
  const min = 0.0;
  const max = 1.0;
  final c = chebCoef(testFunc, n, min, max);

  print("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12");
  for (int i = 0; i <= 20; i++) {
    final x = mapper(i.toDouble(), 0.0, 20.0, min, max);
    final f = testFunc(x);
    final approx = chebApprox(x, n, min, max, c);
    final check = (approx - f).abs() < 1e-12 ? "yes" : "no";
    print(
        "\t${x.toStringAsFixed(3)} \t${f.toStringAsFixed(10)} \t${approx.toStringAsFixed(10)} \t$check");
  }
}
