// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int cmp(List<int> a, List<int> b) {
  final n = a.length < b.length ? a.length : b.length;
  for (var i = 0; i < n; i++) {
    if (a[i] != b[i]) return a[i] > b[i] ? 1 : -1;
  }
  return a.length.compareTo(b.length);
}

void main() {
  final lists = [
    [1, 2, 3, 4, 5],
    [1, 2, 1, 5, 2, 2],
    [1, 2, 1, 5, 2],
    [1, 2, 1, 5, 2],
    [1, 2, 1, 3, 2],
    [1, 2, 0, 4, 4, 0, 0, 0],
    [1, 2, 0, 4, 4, 1, 0, 0],
  ];
  for (var i = 0; i < lists.length; i++) {
    print('list${i + 1} : [${lists[i].join(', ')}]');
  }
  print('');
  for (var i = 0; i + 1 < lists.length; i++) {
    print('list${i + 1} > list${i + 2} = ${cmp(lists[i], lists[i + 1]) > 0 ? 'True' : 'False'}');
  }
}
