// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String nextFrom(Map<String, List<String>> w, String name) {
  while (true) {
    final values = w[name]!;
    final nxt = values.removeAt(0);
    values.add(nxt);
    if (nxt.codeUnitAt(0) >= 48 && nxt.codeUnitAt(0) <= 57) {
      return nxt;
    }
    name = nxt;
  }
}

void main() {
  const groups = [
    'A: 1 2 3',
    'A: 1 B 2; B: 3 4',
    'A: 1 D D; D: 6 7 8',
    'A: 1 B C; B: 3 4; C: 5 B',
  ];
  for (final group in groups) {
    print('Intersecting Number Wheel group:\n  $group');
    final wheel = <String, List<String>>{};
    String? first;
    for (final w in group.trim().split(';')) {
      final parts = w.trim().split(' ');
      final name = parts[0].substring(0, parts[0].length - 1);
      wheel[name] = parts.sublist(1);
      first ??= name;
    }
    final gen = List.generate(20, (_) => nextFrom(wheel, first!)).join(' ');
    print('  Generates:\n    $gen ...\n');
  }
}
