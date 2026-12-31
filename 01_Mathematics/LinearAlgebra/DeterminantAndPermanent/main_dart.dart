// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart prints a double such as -2.0 as "-2.0" and 29556.0 as "29556.0", like Python.
typedef Matrix = List<List<double>>;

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

double determinant(Matrix m) {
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

double permanent(Matrix m) {
  final (sigmas, _) = johnsonTrotter(m.length);
  var sum = 0.0;
  for (final sigma in sigmas) {
    var prod = 1.0;
    for (var i = 0; i < sigma.length; i++) {
      prod *= m[i][sigma[i]];
    }
    sum += prod;
  }
  return sum;
}

void main() {
  final matrices = <Matrix>[
    [
      [1.0]
    ],
    [
      [1.0, 2.0],
      [3.0, 4.0]
    ],
    [
      [2.0, 9.0, 4.0],
      [7.0, 5.0, 3.0],
      [6.0, 1.0, 8.0]
    ],
    [
      [1.0, 2.0, 3.0, 4.0],
      [4.0, 5.0, 6.0, 7.0],
      [7.0, 8.0, 9.0, 10.0],
      [10.0, 11.0, 12.0, 13.0]
    ],
  ];
  for (final m in matrices) {
    print('m${m.length} -> ');
    print('  determinant = ${determinant(m)}');
    print('  permanent   = ${permanent(m)}\n');
  }
}
