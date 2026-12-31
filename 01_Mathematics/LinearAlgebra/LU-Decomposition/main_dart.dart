// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
typedef Matrix = List<List<double>>;

Matrix matrixMultiply(Matrix a, Matrix b) {
  final rows1 = a.length, cols1 = a[0].length;
  final rows2 = b.length, cols2 = b[0].length;
  if (cols1 != rows2) {
    throw ArgumentError('Matrix dimensions do not match for multiplication');
  }
  final result = List.generate(rows1, (_) => List<double>.filled(cols2, 0.0));
  for (var i = 0; i < rows1; i++) {
    for (var j = 0; j < cols2; j++) {
      for (var k = 0; k < rows2; k++) {
        result[i][j] += a[i][k] * b[k][j];
      }
    }
  }
  return result;
}

Matrix pivotize(Matrix m) {
  final n = m.length;
  final im = List.generate(n, (i) => List.generate(n, (j) => i == j ? 1.0 : 0.0));
  for (var i = 0; i < n; i++) {
    var maxVal = m[i][i];
    var row = i;
    for (var j = i; j < n; j++) {
      if (m[j][i] > maxVal) {
        maxVal = m[j][i];
        row = j;
      }
    }
    if (i != row) {
      final t = im[i];
      im[i] = im[row];
      im[row] = t;
    }
  }
  return im;
}

List<Matrix> lu(Matrix a) {
  final n = a.length;
  final l = List.generate(n, (_) => List<double>.filled(n, 0.0));
  final u = List.generate(n, (_) => List<double>.filled(n, 0.0));
  final p = pivotize(a);
  final a2 = matrixMultiply(p, a);

  for (var j = 0; j < n; j++) {
    l[j][j] = 1.0;
    for (var i = 0; i < j + 1; i++) {
      var s1 = 0.0;
      for (var k = 0; k < i; k++) {
        s1 += u[k][j] * l[i][k];
      }
      u[i][j] = a2[i][j] - s1;
    }
    for (var i = j; i < n; i++) {
      var s2 = 0.0;
      for (var k = 0; k < j; k++) {
        s2 += u[k][j] * l[i][k];
      }
      l[i][j] = (a2[i][j] - s2) / u[j][j];
    }
  }
  return [l, u, p];
}

// the title, then each row as "[ a  b  c ]" with every value fixed to prec decimals and right-aligned to width
void printMatrix(String title, Matrix m, int width, int prec) {
  print('\n$title');
  for (final row in m) {
    final cells = row.map((x) => x.toStringAsFixed(prec).padLeft(width));
    print('[ ${cells.join('  ')} ]');
  }
}

void main() {
  final a1 = <List<double>>[
    [1, 3, 5],
    [2, 4, 7],
    [1, 1, 0],
  ];
  final r1 = lu(a1);
  print('EXAMPLE 1:-');
  printMatrix('A:', a1, 1, 0);
  printMatrix('L:', r1[0], 7, 5);
  printMatrix('U:', r1[1], 8, 5);
  printMatrix('P:', r1[2], 1, 0);

  final a2 = <List<double>>[
    [11, 9, 24, 2],
    [1, 5, 2, 6],
    [3, 17, 18, 1],
    [2, 5, 7, 1],
  ];
  final r2 = lu(a2);
  print('\nEXAMPLE 2:-');
  printMatrix('A:', a2, 2, 0);
  printMatrix('L:', r2[0], 7, 5);
  printMatrix('U:', r2[1], 8, 5);
  printMatrix('P:', r2[2], 1, 0);
}
