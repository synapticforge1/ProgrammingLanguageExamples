// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Transliterated from main_v.v (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
List<double> solve(List<List<double>> a, List<double> b) {
  final n = b.length;
  final m = [for (final row in a) List.of(row)];
  final x = List.of(b);
  for (var col = 0; col < n; col++) {
    var piv = col;
    for (var r = col + 1; r < n; r++) {
      if (m[r][col].abs() > m[piv][col].abs()) piv = r;
    }
    if (piv != col) {
      final row = m[col];
      m[col] = m[piv];
      m[piv] = row;
      final t = x[col];
      x[col] = x[piv];
      x[piv] = t;
    }
    for (var r = col + 1; r < n; r++) {
      final factor = m[r][col] / m[col][col];
      for (var c = col; c < n; c++) {
        m[r][c] -= factor * m[col][c];
      }
      x[r] -= factor * x[col];
    }
  }
  final out = List.filled(n, 0.0);
  for (var i = n - 1; i >= 0; i--) {
    var s = x[i];
    for (var c = i + 1; c < n; c++) {
      s -= m[i][c] * out[c];
    }
    out[i] = s / m[i][i];
  }
  return out;
}

// polyfit returns the coefficients (highest degree first) of the
// polynomial of that degree minimising the squared error on (xs, ys).
List<double> polyfit(List<double> xs, List<double> ys, int degree) {
  final m = degree + 1;
  // Powers of x, computed once: xp[k][i] = xs[i]^k.
  final xp = [List.filled(xs.length, 1.0)];
  for (var k = 1; k <= 2 * degree; k++) {
    xp.add([for (var i = 0; i < xs.length; i++) xp[k - 1][i] * xs[i]]);
  }
  // Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
  final a = List.generate(m, (_) => List.filled(m, 0.0));
  final b = List.filled(m, 0.0);
  for (var p = 0; p < m; p++) {
    for (var q = 0; q < m; q++) {
      for (var i = 0; i < xs.length; i++) {
        a[p][q] += xp[p + q][i];
      }
    }
    for (var i = 0; i < ys.length; i++) {
      b[p] += ys[i] * xp[p][i];
    }
  }
  return solve(a, b).reversed.toList(); // solve gives ascending powers
}

void main() {
  final xs = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];
  final ys = [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0];
  final s = [for (final c in polyfit(xs, ys, 2)) c.toStringAsFixed(1)];
  print('Coefficients (High to Low): [${s.join(', ')}]');
  print('Equation: ${s[0]}x^2 + ${s[1]}x + ${s[2]}');
}
