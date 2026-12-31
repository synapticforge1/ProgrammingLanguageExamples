// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The ^ operator is overloaded for Matrix: m ^ n is the matrix m multiplied n times.
class Matrix {
  final List<List<int>> data;
  Matrix(this.data);

  static Matrix identity(int size) => Matrix([
        for (var i = 0; i < size; i++) [for (var j = 0; j < size; j++) i == j ? 1 : 0]
      ]);

  Matrix operator *(Matrix other) => Matrix([
        for (final row in data)
          [
            for (var c = 0; c < other.data[0].length; c++)
              [for (var k = 0; k < row.length; k++) row[k] * other.data[k][c]].reduce((a, b) => a + b)
          ]
      ]);

  Matrix operator ^(int pow) {
    if (pow < 0) throw ArgumentError('Only non-negative, integer powers allowed');
    var accumulator = identity(data.length);
    for (var i = 0; i < pow; i++) {
      accumulator = accumulator * this;
    }
    return accumulator;
  }

  @override
  String toString() =>
      data.map((row) => row.map((cell) => cell.toString().padLeft(5)).join(' ')).join('\n');
}

void main() {
  final m = Matrix([
    [3, 2],
    [2, 1]
  ]);
  for (var i = 0; i < 11; i++) {
    print('\n$i:');
    print(m ^ i);
  }
}
