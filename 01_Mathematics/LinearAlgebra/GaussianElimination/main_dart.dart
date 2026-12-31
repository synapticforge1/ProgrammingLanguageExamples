// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

// Lower Upper Decomposition (in place); null for a singular matrix
List<int>? ludcmp(List<List<double>> A) {
  final n = A.length;
  final idx = List<int>.filled(n, 0);
  final vv = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    var max = 0.0;
    for (var j = 0; j < n; j++) {
      final temp = A[i][j].abs();
      if (temp > max) max = temp;
    }
    if (max == 0) return null; // Singular Matrix!
    vv[i] = 1 / max; // Scaling
  }
  const tiny = 1e-20; // in case pivot element is zero
  for (var i = 0;; i++) {
    for (var j = 0; j < i; j++) {
      var sum = A[j][i];
      for (var k = 0; k < j; k++) sum -= A[j][k] * A[k][i];
      A[j][i] = sum;
    }
    var jmax = 0;
    var max = 0.0;
    for (var j = i; j < n; j++) {
      var sum = A[j][i];
      for (var k = 0; k < i; k++) sum -= A[j][k] * A[k][i];
      A[j][i] = sum;
      final temp = vv[j] * sum.abs();
      if (temp >= max) {
        max = temp;
        jmax = j;
      }
    }
    if (i <= jmax) {
      for (var j = 0; j < n; j++) {
        final temp = A[jmax][j];
        A[jmax][j] = A[i][j];
        A[i][j] = temp;
      }
      vv[jmax] = vv[i];
    }
    idx[i] = jmax;
    if (i == n - 1) break;
    var temp = A[i][i];
    if (temp == 0) A[i][i] = temp = tiny;
    temp = 1 / temp;
    for (var j = i + 1; j < n; j++) A[j][i] *= temp;
  }
  return idx;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
void lubksb(List<List<double>> A, List<int> idx, List<double> b) {
  final n = idx.length;
  var ii = -1;
  for (var i = 0; i < n; i++) {
    final ix = idx[i];
    var sum = b[ix];
    b[ix] = b[i];
    if (ii > -1) {
      for (var j = ii; j < i; j++) sum -= A[i][j] * b[j];
    } else if (sum != 0) {
      ii = i;
    }
    b[i] = sum;
  }
  for (var i = n - 1; i >= 0; i--) {
    var sum = b[i];
    for (var j = i + 1; j < n; j++) sum -= A[i][j] * b[j];
    b[i] = sum / A[i][i];
  }
}

void main() {
  final A = <List<double>>[
    [1.00, 0.00, 0.00, 0.00, 0.00, 0.00],
    [1.00, 0.63, 0.39, 0.25, 0.16, 0.10],
    [1.00, 1.26, 1.58, 1.98, 2.49, 3.13],
    [1.00, 1.88, 3.55, 6.70, 12.62, 23.80],
    [1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
    [1.00, 3.14, 9.87, 31.01, 97.41, 306.02]
  ];
  final b = <double>[-0.01, 0.61, 0.91, 0.99, 0.60, 0.02];
  final idx = ludcmp(A);
  if (idx == null) return;
  lubksb(A, idx, b);
  print('[${b.map(fmt).join(', ')}]');
}
