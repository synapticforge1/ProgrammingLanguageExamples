// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final a1 = ['a', 'b', 'c'];
  final a2 = ['A', 'B', 'C'];
  final a3 = [1, 2, 3];
  for (var i = 0; i < a1.length; i++) {
    print('${a1[i]}${a2[i]}${a3[i]}');
  }
}
