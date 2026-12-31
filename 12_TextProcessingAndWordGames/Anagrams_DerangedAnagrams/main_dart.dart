// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

bool deranged(String a, String b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] == b[i]) return false;
  }
  return true;
}

void main() {
  final words = File('rsc/unixdict.txt').readAsStringSync().split('\n');

  final m = <String, List<String>>{};
  var bestLen = 0;
  var w1 = '', w2 = '';

  for (final w in words) {
    // don't bother: too short to beat current record
    if (w.length <= bestLen) continue;

    // save strings in map, with sorted string as key
    final letters = w.split('')..sort();
    final k = letters.join('');

    if (!m.containsKey(k)) {
      m[k] = [w];
      continue;
    }

    for (final c in m[k]!) {
      if (deranged(w, c)) {
        bestLen = w.length;
        w1 = c;
        w2 = w;
        break;
      }
    }

    m[k]!.add(w);
  }

  print('$w1 $w2');
}
