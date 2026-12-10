// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

// Returns n when every character of the word is used exactly n times, else 0
int isogramLevel(String word) {
  final counts = <String, int>{};
  for (final ch in word.toLowerCase().split('')) {
    counts[ch] = (counts[ch] ?? 0) + 1;
  }
  if (counts.isEmpty) return 0;
  final n = counts.values.first;
  return counts.values.every((c) => c == n) ? n : 0;
}

String pyList(List<String> v) => '[${v.map((w) => "'$w'").join(', ')}]';

void main() {
  final words = File('rsc/unixdict.txt').readAsLinesSync().map((l) => l.trim()).toList();

  final isograms = <int, List<String>>{};
  for (final word in words) {
    final n = isogramLevel(word);
    if (n > 0) isograms.putIfAbsent(n, () => []).add(word);
  }

  // Longest first, then alphabetical
  for (final list in isograms.values) {
    list.sort((a, b) => a.length != b.length ? b.length - a.length : a.compareTo(b));
  }

  final keys = isograms.keys.toList()..sort((a, b) => b.compareTo(a));
  for (final k in keys) {
    if (k > 1) {
      print('(${isograms[k]!.length}) $k-isograms: ${pyList(isograms[k]!)}');
    }
  }

  const minChars = 10;
  final large = (isograms[1] ?? []).where((w) => w.length > minChars).toList();
  print('\n(${large.length}) heterograms with more than $minChars chars:');
  print(pyList(large));
}
