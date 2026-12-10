// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
double perm(double n, double k) {
  double result = 1.0;
  for (double i = 0.0; i < k; i += 1.0) {
    result *= n - i;
  }
  return result;
}

double comb(double n, double k) {
  return perm(n, k) / perm(k, k);
}

void main() {
  const double P = 12.0;
  const double C = 60.0;
  for (double j = 1.0; j < P; j += 1.0) {
    print('P($P,$j) = ${perm(P, j).floor()}');
  }
  for (double k = 10.0; k < C; k += 10.0) {
    print('C($C,$k) = ${comb(C, k).floor()}');
  }
}
