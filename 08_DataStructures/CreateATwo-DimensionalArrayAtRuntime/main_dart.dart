// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final dim = [4, 5]; // rows, columns
  final array = List.generate(dim[0], (_) => List.filled(dim[1], 0));

  for (var i = 0; i < dim[0]; i++) {
    for (var j = 0; j < dim[1]; j++) {
      array[i][j] = 1 + i + j;
    }
  }

  for (final row in array) {
    print('[ ${row.join(', ')} ]');
  }
}
