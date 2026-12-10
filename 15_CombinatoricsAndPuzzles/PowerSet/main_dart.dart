// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<List<int>> powersetlist(List<int> s) {
  var r = <List<int>>[<int>[]];
  for (final e in s) {
    print('r: ${r.toString().padRight(55)} e: $e');
    r = [...r, ...r.map((x) => [...x, e])];
  }
  return r;
}

void main() {
  final s = [0, 1, 2, 3];
  print('\npowersetlist($s) =\n  ${powersetlist(s)}');
}
