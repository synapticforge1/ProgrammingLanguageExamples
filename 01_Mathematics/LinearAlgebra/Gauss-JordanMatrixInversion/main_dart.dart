// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
typedef Matrix = List<List<double>>;

Matrix inverse(Matrix m) {
  final len = m.length;
  for (final row in m) {
    if (row.length != len) throw ArgumentError('Not a square matrix');
  }
  // augment by identity matrix to the right
  final aug = List.generate(len, (i) {
    final row = List<double>.filled(2 * len, 0.0);
    for (var j = 0; j < len; j++) {
      row[j] = m[i][j];
    }
    row[i + len] = 1.0;
    return row;
  });
  toReducedRowEchelonForm(aug);
  return List.generate(len, (i) => aug[i].sublist(len));
}

// note: this mutates the matrix in place
void toReducedRowEchelonForm(Matrix m) {
  var lead = 0;
  final rowCount = m.length, colCount = m[0].length;
  for (var r = 0; r < rowCount; r++) {
    if (colCount <= lead) return;
    var i = r;
    while (m[i][lead] == 0) {
      i++;
      if (rowCount == i) {
        i = r;
        lead++;
        if (colCount == lead) return;
      }
    }
    final temp = m[i];
    m[i] = m[r];
    m[r] = temp;
    final div = m[r][lead];
    if (div != 0) {
      for (var j = 0; j < colCount; j++) {
        m[r][j] /= div;
      }
    }
    for (var k = 0; k < rowCount; k++) {
      if (k != r) {
        final mult = m[k][lead];
        for (var j = 0; j < colCount; j++) {
          m[k][j] -= m[r][j] * mult;
        }
      }
    }
    lead++;
  }
}

void printf(Matrix m, String title) {
  print(title);
  print('');
  final n = m.length;
  for (var r = 0; r < n; r++) {
    final vals = m[r].map((v) => v.toStringAsFixed(6).padLeft(10)).join(' ');
    print((r == 0 ? '[[' : ' [') + vals + (r == n - 1 ? ']]' : ']'));
  }
  print('');
}

void main() {
  final a = [
    [1.0, 2.0, 3.0],
    [4.0, 1.0, 6.0],
    [7.0, 8.0, 9.0],
  ];
  printf(inverse(a), 'Inverse of A is :');

  final b = [
    [2.0, -1.0, 0.0],
    [-1.0, 2.0, -1.0],
    [0.0, -1.0, 2.0],
  ];
  printf(inverse(b), 'Inverse of B is :');
}
