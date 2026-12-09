// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sortDisjointSublist(List<int> data, Set<int> indices) {
  final idx = indices.toList()..sort();
  final values = idx.map((i) => data[i]).toList()..sort();
  for (var k = 0; k < idx.length; k++) {
    data[idx[k]] = values[k];
  }
}

void main() {
  final d = [7, 6, 5, 4, 3, 2, 1, 0];
  sortDisjointSublist(d, {6, 1, 7});
  print(d);
}
