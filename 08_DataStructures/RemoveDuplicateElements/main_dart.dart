// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final List<Object> items = [1, 2, 3, 'a', 'b', 'c', 2, 3, 4, 'b', 'c', 'd'];
  final List<Object> unique = [];
  for (final x in items) {
    if (!unique.contains(x)) {
      unique.add(x);
    }
  }
  print('[${unique.map((x) => x is String ? "'$x'" : '$x').join(', ')}]');
}
