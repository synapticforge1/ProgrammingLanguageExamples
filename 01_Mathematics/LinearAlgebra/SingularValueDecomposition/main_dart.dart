// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
import 'dart:math' as math;

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

String rowText(List<double> r) => '[${r.map(fmt).join(', ')}]';

List<List<double>> zeros(int r, int c) => List.generate(r, (_) => List<double>.filled(c, 0.0));

// a = u * diag(sigma) * vt
(List<List<double>>, List<double>, List<List<double>>) svd(List<List<double>> a) {
  final m = a.length, n = a[0].length;
  final w = [for (final r in a) List<double>.from(r)];
  final v = zeros(n, n);
  for (var i = 0; i < n; i++) {
    v[i][i] = 1.0;
  }
  for (var sweep = 0; sweep < 100; sweep++) {
    var off = 0.0;
    for (var p = 0; p < n - 1; p++) {
      for (var q = p + 1; q < n; q++) {
        var alpha = 0.0, beta = 0.0, gamma = 0.0;
        for (var i = 0; i < m; i++) {
          alpha += w[i][p] * w[i][p];
          beta += w[i][q] * w[i][q];
          gamma += w[i][p] * w[i][q];
        }
        off = math.max(off, gamma.abs());
        if (alpha == 0.0 || beta == 0.0 || gamma.abs() <= 1e-14 * math.sqrt(alpha * beta)) continue;
        final zeta = (beta - alpha) / (2.0 * gamma);
        final t = (zeta < 0 ? -1.0 : 1.0) / (zeta.abs() + math.sqrt(1.0 + zeta * zeta));
        final c = 1.0 / math.sqrt(1.0 + t * t);
        final s = c * t;
        for (var i = 0; i < m; i++) {
          final wp = w[i][p], wq = w[i][q];
          w[i][p] = c * wp - s * wq;
          w[i][q] = s * wp + c * wq;
        }
        for (var i = 0; i < n; i++) {
          final vp = v[i][p], vq = v[i][q];
          v[i][p] = c * vp - s * vq;
          v[i][q] = s * vp + c * vq;
        }
      }
    }
    if (off < 1e-13) break;
  }
  final sg = List<double>.filled(n, 0.0);
  final uu = zeros(m, n);
  for (var j = 0; j < n; j++) {
    var norm = 0.0;
    for (var i = 0; i < m; i++) {
      norm += w[i][j] * w[i][j];
    }
    sg[j] = math.sqrt(norm);
    if (sg[j] > 0.0) {
      for (var i = 0; i < m; i++) {
        uu[i][j] = w[i][j] / sg[j];
      }
    }
  }
  // order of the columns by singular value, descending (insertion sort, stable)
  final order = <int>[];
  for (var j = 0; j < n; j++) {
    var k = order.length;
    while (k > 0 && sg[order[k - 1]] < sg[j]) {
      k--;
    }
    order.insert(k, j);
  }
  final u = zeros(m, n), vt = zeros(n, n);
  final sigma = List<double>.filled(n, 0.0);
  for (var nj = 0; nj < n; nj++) {
    final oj = order[nj];
    sigma[nj] = sg[oj];
    for (var i = 0; i < m; i++) {
      u[i][nj] = uu[i][oj];
    }
    for (var i = 0; i < n; i++) {
      vt[nj][i] = v[i][oj];
    }
  }
  for (var j = 0; j < n; j++) {
    var first = 0.0;
    for (var i = 0; i < m; i++) {
      if (u[i][j].abs() > 1e-9) {
        first = u[i][j];
        break;
      }
    }
    if (first < 0.0) {
      for (var i = 0; i < m; i++) {
        u[i][j] = -u[i][j];
      }
      for (var i = 0; i < n; i++) {
        vt[j][i] = -vt[j][i];
      }
    }
  }
  return (u, sigma, vt);
}

void main() {
  final data = <List<List<double>>>[
    [[3, 0], [4, 5]],
    [[1, 2], [4, 5], [5, 3]],
  ];
  for (var idx = 0; idx < data.length; idx++) {
    final a = data[idx];
    final m = a.length, n = a[0].length;
    final (u, sigma, vt) = svd(a);
    if (idx > 0) print('');
    print('A ($m x $n):');
    a.forEach((r) => print(rowText(r)));
    print('\nU Factor:');
    u.forEach((r) => print(rowText(r)));
    print('\nSingular Values:');
    print(rowText(sigma));
    print('\nVT Factor:');
    vt.forEach((r) => print(rowText(r)));
    var err = 0.0;
    for (var i = 0; i < m; i++) {
      for (var j = 0; j < n; j++) {
        var sum = 0.0;
        for (var k = 0; k < n; k++) {
          sum += u[i][k] * sigma[k] * vt[k][j];
        }
        err = math.max(err, (sum - a[i][j]).abs());
      }
    }
    print('\nU * Sigma * VT reproduces A: ${err < 1e-12 ? 'yes' : 'no'}');
  }
}
