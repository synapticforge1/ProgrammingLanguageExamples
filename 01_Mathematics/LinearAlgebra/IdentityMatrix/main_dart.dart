// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<List<int>> identityMatrix(int n) {
  return List.generate(n, (i) => List.generate(n, (j) => i == j ? 1 : 0));
}

void main() {
  print('');
  print('Identity_Matrix_n5: ');
  print('');
  for (final row in identityMatrix(5)) {
    print('[${row.join(', ')}]');
  }
}
