// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<List<int>> transpose(List<List<int>> m) {
  if (m.isEmpty || m[0].isEmpty) return [];
  final colCount = m[0].length;
  final rowCount = m.length;
  return [
    for (var col = 0; col < colCount; col++)
      [for (var row = 0; row < rowCount; row++) m[row][col]]
  ];
}

void printMatrix(String label, List<List<int>> matrix) {
  print('$label:');
  if (matrix.isEmpty) {
    print('  []');
    return;
  }
  for (final row in matrix) {
    print('  $row');
  }
  print('');
}

void main() {
  final lls = [
    [1, 2, 3],
    [4, 5, 6],
    [7, 8, 9]
  ];
  printMatrix('Original', lls);
  printMatrix('Transposed', transpose(lls));
}
