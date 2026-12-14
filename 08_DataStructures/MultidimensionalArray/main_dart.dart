// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat list; `fortran` selects column-major (order='F') storage.
class Matrix {
  final List<int> data;
  final int rows, cols;
  final bool fortran;
  Matrix(this.data, this.rows, this.cols, this.fortran);

  int get(int i, int j) => data[fortran ? j * rows + i : i * cols + j];
}

String formatVec(List<int> v) => '[${v.join(' ')}]';

void printMatrix(String name, Matrix m) {
  print('$name:');
  for (var i = 0; i < m.rows; i++) {
    final row = [for (var j = 0; j < m.cols; j++) m.get(i, j)];
    print('${i == 0 ? '[' : ' '}${formatVec(row)}${i == m.rows - 1 ? ']' : ''}');
  }
  print('');
}

// a.reshape(-1): row by row (C order)
List<int> reshape(Matrix m) =>
    [for (var i = 0; i < m.rows; i++) for (var j = 0; j < m.cols; j++) m.get(i, j)];

// a.reshape(-1, order='F'): column by column
List<int> reshapeOrderF(Matrix m) =>
    [for (var j = 0; j < m.cols; j++) for (var i = 0; i < m.rows; i++) m.get(i, j)];

void main() {
  final a = Matrix([1, 2, 3, 4], 2, 2, false); // stored 1 2 3 4, row-major
  final b = Matrix([1, 3, 2, 4], 2, 2, true); // same values, stored column-major

  printMatrix('a', a);
  printMatrix('b', b);
  print('reshaped a:\n${formatVec(reshape(a))}\n');
  print('reshaped b:\n${formatVec(reshape(b))}\n');
  print('reshaped b order a:\n${formatVec(reshapeOrderF(b))}');
}
