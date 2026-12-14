// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<T> concatenateArrays<T>(List<T> x, List<T> y) {
  return [...x, ...y];
}

void main() {
  final aVec = [1, 2, 3, 4, 5];
  final bVec = List.filled(5, 6);
  final cVec = concatenateArrays(aVec, bVec);
  print('$aVec ~ $bVec => $cVec');
}
