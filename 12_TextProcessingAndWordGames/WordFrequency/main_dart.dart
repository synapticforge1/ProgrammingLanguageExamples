// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  final text = File('rsc/les_mis_135-0.txt').readAsStringSync().toLowerCase();
  // Letters, digits and underscore (Unicode-aware, like Python's \w)
  final words = RegExp(r'[\p{L}\p{N}_]+', unicode: true);
  final counts = <String, int>{}; // keeps first-seen order
  for (final m in words.allMatches(text)) {
    final w = m.group(0)!;
    counts[w] = (counts[w] ?? 0) + 1;
  }
  // List.sort is not stable: break ties by first-seen position
  final order = <String, int>{};
  for (final w in counts.keys) {
    order[w] = order.length;
  }
  final sorted = counts.entries.toList()
    ..sort((a, b) {
      final c = b.value.compareTo(a.value);
      return c != 0 ? c : order[a.key]!.compareTo(order[b.key]!);
    });
  print('WORD'.padLeft(10) + ' ' + 'COUNT'.padLeft(6));
  for (final e in sorted.take(10)) {
    print(e.key.padLeft(10) + ' ' + e.value.toString().padLeft(6));
  }
}
