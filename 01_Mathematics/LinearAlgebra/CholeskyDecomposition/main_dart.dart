// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

void printMatrix(List<List<double>> a) {
  for (final row in a) {
    print(row.map((x) => x.toStringAsFixed(5).padLeft(9)).join(', '));
  }
}

List<List<double>> cholesky(List<List<double>> a) {
  final n = a.length;
  final ret = List.generate(n, (_) => List<double>.filled(n, 0.0));
  for (var r = 0; r < n; r++) {
    for (var c = 0; c <= r; c++) {
      if (c == r) {
        var sum = 0.0;
        for (var i = 0; i < c; i++) {
          sum += ret[c][i] * ret[c][i];
        }
        ret[c][c] = sqrt(a[c][c] - sum);
      } else {
        var sum = 0.0;
        for (var i = 0; i < c; i++) {
          sum += ret[r][i] * ret[c][i];
        }
        ret[r][c] = (a[r][c] - sum) / ret[c][c];
      }
    }
  }
  return ret;
}

void main() {
  final test1 = [
    [25.0, 15.0, -5.0],
    [15.0, 18.0, 0.0],
    [-5.0, 0.0, 11.0],
  ];
  final test2 = [
    [18.0, 22.0, 54.0, 42.0],
    [22.0, 70.0, 86.0, 62.0],
    [54.0, 86.0, 174.0, 134.0],
    [42.0, 62.0, 134.0, 106.0],
  ];

  final chol1 = cholesky(test1);
  final chol2 = cholesky(test2);

  print('Test 1: ');
  printMatrix(test1);
  print('');
  print('Lower Cholesky 1: ');
  printMatrix(chol1);
  print('');
  print('Test 2: ');
  printMatrix(test2);
  print('');
  print('Lower Cholesky 2: ');
  printMatrix(chol2);
}
