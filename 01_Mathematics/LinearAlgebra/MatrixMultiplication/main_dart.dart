// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

typedef Vector = List<double>;
typedef Matrix = List<Vector>;

Matrix matrixMultiply(Matrix a, Matrix b) {
  final rows1 = a.length;
  final cols1 = a[0].length;
  final rows2 = b.length;
  final cols2 = b[0].length;

  if (cols1 != rows2) {
    throw Exception("Matrix dimensions do not match for multiplication");
  }

  final result = List.generate(rows1, (_) => List<double>.filled(cols2, 0));

  for (var i = 0; i < rows1; i++) {
    for (var j = 0; j < cols2; j++) {
      for (var k = 0; k < rows2; k++) {
        result[i][j] += a[i][k] * b[k][j];
      }
    }
  }

  return result;
}

void printMatrix(Matrix m) {
  for (final row in m) {
    final formattedRow = row.map((val) => val.toStringAsFixed(2).padLeft(8)).join(", ");
    stdout.writeln("[$formattedRow]");
  }
}

void main() {
  final Matrix m1 = [
    [-1.0, 1.0, 4.0],
    [6.0, -4.0, 2.0],
    [-3.0, 5.0, 0.0],
    [3.0, 7.0, -2.0]
  ];

  final Matrix m2 = [
    [-1.0, 1.0, 4.0, 8.0],
    [6.0, 9.0, 10.0, 2.0],
    [11.0, -4.0, 5.0, -3.0]
  ];

  printMatrix(matrixMultiply(m1, m2));
}
