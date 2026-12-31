// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

typedef Mat = List<List<double>>;

Mat zeros(int m, int n) => List.generate(m, (_) => List<double>.filled(n, 0.0));

Mat eye(int n) {
  final a = zeros(n, n);
  for (var i = 0; i < n; i++) {
    a[i][i] = 1.0;
  }
  return a;
}

Mat matmul(Mat a, Mat b) {
  final c = zeros(a.length, b[0].length);
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b[0].length; j++) {
      for (var k = 0; k < b.length; k++) {
        c[i][j] += a[i][k] * b[k][j];
      }
    }
  }
  return c;
}

Mat transpose(Mat a) {
  final t = zeros(a[0].length, a.length);
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < a[0].length; j++) {
      t[j][i] = a[i][j];
    }
  }
  return t;
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
Mat makeHouseholder(List<double> a) {
  var s = 0.0;
  for (final x in a) {
    s += x * x;
  }
  final norm = sqrt(s);
  final d = a[0] + (a[0] >= 0 ? norm : -norm);
  final v = [for (final x in a) x / d];
  v[0] = 1.0;
  var vv = 0.0;
  for (final x in v) {
    vv += x * x;
  }
  final h = eye(a.length);
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < a.length; j++) {
      h[i][j] -= (2 / vv) * v[i] * v[j];
    }
  }
  return h;
}

(Mat, Mat) qr(Mat a0) {
  final m = a0.length, n = a0[0].length;
  var a = a0;
  var q = eye(m);
  for (var i = 0; i < n - (m == n ? 1 : 0); i++) {
    final h = eye(m);
    final sub = makeHouseholder([for (var r = i; r < m; r++) a[r][i]]);
    for (var r = 0; r < m - i; r++) {
      for (var c = 0; c < m - i; c++) {
        h[i + r][i + c] = sub[r][c];
      }
    }
    q = matmul(q, h);
    a = matmul(h, a);
  }
  return (q, a);
}

List<double> lsqr(Mat a, List<double> b) {
  final (q, r) = qr(a);
  final n = r[0].length;
  final qtb = [
    for (var i = 0; i < n; i++)
      [for (var k = 0; k < q.length; k++) q[k][i] * b[k]].fold(0.0, (s, e) => s + e)
  ];
  final x = List<double>.filled(n, 0.0);
  for (var i = n - 1; i >= 0; i--) {
    var s = 0.0;
    for (var j = i + 1; j < n; j++) {
      s += r[i][j] * x[j];
    }
    x[i] = (qtb[i] - s) / r[i][i];
  }
  return x;
}

List<double> polyfit(List<double> x, List<double> y, int n) {
  final a = zeros(x.length, n + 1);
  for (var i = 0; i < x.length; i++) {
    var p = 1.0;
    for (var j = 0; j <= n; j++) {
      a[i][j] = p;
      p *= x[i];
    }
  }
  return lsqr(a, y);
}

// Python repr of round(x, 6); -0.0 shows as 0.0
String fmt(double x) {
  var s = x.toStringAsFixed(6);
  while (s.endsWith('0') && !s.endsWith('.0')) {
    s = s.substring(0, s.length - 1);
  }
  return s == '-0.0' ? '0.0' : s;
}

void show(Mat m) {
  for (final row in m) {
    print('[${row.map(fmt).join(' ')}]');
  }
}

void main() {
  final a = [
    [12.0, -51.0, 4.0],
    [6.0, 167.0, -68.0],
    [-4.0, 24.0, -41.0],
  ];
  final (q, r) = qr(a);
  print('q:');
  show(q);
  print('r:');
  show(r);

  final x = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];
  final y = [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0];
  print('\npolyfit:');
  show([polyfit(x, y, 2)]);
}
