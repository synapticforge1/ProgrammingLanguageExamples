// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

(List<List<int>>, List<int>) johnsonTrotter(int n) {
  final p = List<int>.generate(n, (i) => i); // permutation
  final q = List<int>.generate(n, (i) => i); // inverse permutation
  final d = List<int>.filled(n, -1); // direction = 1 or -1
  var sign = 1;
  final perms = <List<int>>[];
  final signs = <int>[];

  void permute(int k) {
    if (k >= n) {
      perms.add(List<int>.of(p));
      signs.add(sign);
      sign *= -1;
      return;
    }
    permute(k + 1);
    for (var i = 0; i < k; i++) {
      final z = p[q[k] + d[k]];
      p[q[k]] = z;
      p[q[k] + d[k]] = k;
      q[z] = q[k];
      q[k] += d[k];
      permute(k + 1);
    }
    d[k] *= -1;
  }

  permute(0);
  return (perms, signs);
}

double determinant(List<List<double>> m) {
  final (sigmas, signs) = johnsonTrotter(m.length);
  var sum = 0.0;
  for (var i = 0; i < sigmas.length; i++) {
    var prod = 1.0;
    for (var j = 0; j < sigmas[i].length; j++) {
      prod *= m[j][sigmas[i][j]];
    }
    sum += signs[i] * prod;
  }
  return sum;
}

List<double> cramer(List<List<double>> m, List<double> d) {
  final divisor = determinant(m);
  final n = m.length;
  final numerators = List.generate(n, (_) => [for (final row in m) List<double>.of(row)]);
  final v = List<double>.filled(n, 0.0);
  for (var i = 0; i < n; i++) {
    for (var j = 0; j < n; j++) {
      numerators[i][j][i] = d[j];
    }
  }
  for (var i = 0; i < n; i++) {
    v[i] = determinant(numerators[i]) / divisor;
  }
  return v;
}

void main() {
  final m = <List<double>>[
    [2, -1, 5, 1],
    [3, 2, 2, -6],
    [1, 3, 3, -1],
    [5, -2, -3, 3],
  ];
  final d = <double>[-3, -32, -47, 49];
  final r = cramer(m, d);
  print('w = ${fmt(r[0])}, x = ${fmt(r[1])}, y = ${fmt(r[2])}, z = ${fmt(r[3])}');
}
