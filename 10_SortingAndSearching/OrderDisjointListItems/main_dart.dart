// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<String> toks(String s) => s.contains(' ')
    ? s.split(' ').where((w) => w.isNotEmpty).toList()
    : s.split('').toList();

void orderDisjoint(List<String> data, List<String> items) {
  final used = List<bool>.filled(data.length, false);
  final idx = <int>[];
  for (final it in items) {
    for (var j = 0; j < data.length; j++) {
      if (!used[j] && data[j] == it) {
        used[j] = true;
        idx.add(j);
        break;
      }
    }
  }
  idx.sort();
  for (var i = 0; i < idx.length; i++) {
    data[idx[i]] = items[i];
  }
}

void main() {
  final cases = [
    ['the cat sat on the mat', 'mat cat'], ['the cat sat on the mat', 'cat mat'],
    ['ABCABCABC', 'CACA'], ['ABCABDABE', 'EADA'], ['AB', 'B'], ['AB', 'BA'], ['ABBA', 'BA'],
    ['', ''], ['A', 'A'], ['AB', ''], ['ABBA', 'AB'], ['ABAB', 'AB'], ['ABAB', 'BABA'],
    ['ABCCBA', 'ACAC'], ['ABCCBA', 'CACA'],
  ];
  for (final c in cases) {
    final d = toks(c[0]);
    final it = toks(c[1]);
    final a = "'${d.join(' ')}'".padRight(24);
    final b = "'${it.join(' ')}'".padRight(9);
    orderDisjoint(d, it);
    print("Data M: $a Order N: $b -> M' '${d.join(' ')}'");
  }
}
