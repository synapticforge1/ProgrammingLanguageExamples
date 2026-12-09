// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<int> lexOrder(int n) {
  final first = n < 1 ? n : 1;
  final last = n < 1 ? 1 : n;
  final strs = [for (var i = first; i <= last; i++) i.toString()]..sort();
  return strs.map(int.parse).toList();
}

void main() {
  print('In lexicographical order:\n');
  for (final n in [0, 5, 13, 21, -22]) {
    print('${n.toString().padLeft(3)}: [${lexOrder(n).join(', ')}]');
  }
}
