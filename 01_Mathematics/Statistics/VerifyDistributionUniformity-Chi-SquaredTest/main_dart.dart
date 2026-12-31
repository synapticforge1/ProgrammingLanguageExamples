// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

/// Numerical integration method
double simpson38(double Function(double) f, double a, double b, int n) {
  final h = (b - a) / n;
  final h1 = h / 3.0;
  double sum = f(a) + f(b);

  for (int j = 3 * n - 1; j > 0; j--) {
    final l1 = j % 3 != 0 ? 3.0 : 2.0;
    sum += l1 * f(a + h1 * j);
  }
  return h * sum / 8.0;
}

const int A = 12;

final List<double> coefs = () {
  double k1Factrl = 1.0;
  final c = [sqrt(2.0 * pi)];
  for (int k = 1; k < A; k++) {
    c.add(exp(A - k) * pow(A - k, k - 0.5) / k1Factrl);
    k1Factrl *= -k;
  }
  return c;
}();

double gammaSpouge(double z) {
  double accum = coefs[0];
  for (int k = 1; k < A; k++) {
    accum += coefs[k] / (z + k);
  }
  accum *= exp(-(z + A)) * pow(z + A, z + 0.5);
  return accum / z;
}

double gammaIncompleteQ(double a, double x) {
  const h = 1.5e-2; // approximate integration step size
  final aa1 = a - 1;
  double f0(double t) => pow(t, aa1) * exp(-t);

  // this cuts off the tail of the integration to speed things up
  double y = aa1;
  while (f0(y) * (x - y) > 2.0e-8 && y < x) {
    y += 0.4;
  }
  if (y > x) y = x;

  return 1.0 - simpson38(f0, 0, y, (y / h).toInt()) / gammaSpouge(a);
}

double chi2UniformDistance(List<int> ds) {
  final expected = ds.reduce((a, b) => a + b) / ds.length;
  double sum = 0.0;
  for (final d in ds) {
    final x = d - expected;
    sum += x * x;
  }
  return sum / expected;
}

double chi2Probability(int dof, double distance) {
  return gammaIncompleteQ(0.5 * dof, 0.5 * distance);
}

bool chiIsUniform(List<int> dset, double significance) {
  final dof = dset.length - 1;
  final dist = chi2UniformDistance(dset);
  return chi2Probability(dof, dist) > significance;
}

void main() {
  const dsets = [
    [199809, 200665, 199607, 200270, 199649],
    [522573, 244456, 139979, 71531, 21461],
  ];

  for (final ds in dsets) {
    print('Data set: $ds');
    final dist = chi2UniformDistance(ds);
    final dof = ds.length - 1;
    print('dof: $dof distance: ${dist.toStringAsFixed(4)}');
    final prob = chi2Probability(dof, dist);
    print('probability: ${prob.toStringAsFixed(4)}');
    print('uniform?  ${chiIsUniform(ds, 0.05) ? 'Yes' : 'No'}');
  }
}
