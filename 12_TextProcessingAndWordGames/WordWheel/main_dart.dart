// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

Map<String, int> getCounts(String s) {
  final counts = <String, int>{};
  for (final c in s.split('')) {
    counts[c] = (counts[c] ?? 0) + 1;
  }
  return counts;
}

void main() {
  final chars = 'NDEOKGELW'.toLowerCase();
  final gridCount = getCounts(chars);
  final mid = chars[4];

  final words = File('rsc/unixdict.txt')
      .readAsStringSync()
      .toLowerCase()
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.length > 2 && w.length < 10);

  final found = <String>[];
  for (final word in words) {
    if (!word.contains(mid)) continue;
    var ok = true;
    getCounts(word).forEach((c, n) {
      if ((gridCount[c] ?? 0) < n) ok = false;
    });
    if (ok) found.add(word);
  }
  print('Found ${found.length} words:');
  for (final w in found) {
    print(w);
  }
}
