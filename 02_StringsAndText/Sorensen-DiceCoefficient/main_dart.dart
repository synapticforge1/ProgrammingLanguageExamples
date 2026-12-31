// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

// convert a phrase into a count of bigram tokens of its words
Map<String, int> tokenizetext(String txt) {
  final tokens = <String, int>{};
  for (final wrd in txt.toLowerCase().split(' ')) {
    final r = wrd.runes.toList();
    if (r.length == 1) {
      tokens[wrd] = (tokens[wrd] ?? 0) + 1;
    } else {
      for (var i = 0; i + 1 < r.length; i++) {
        final k = String.fromCharCodes(r.sublist(i, i + 2));
        tokens[k] = (tokens[k] ?? 0) + 1;
      }
    }
  }
  return tokens;
}

// Sorenson-Dice similarity of multisets
double sorensonDice(String text1, String text2) {
  final bc1 = tokenizetext(text1), bc2 = tokenizetext(text2);
  var inter = 0, total = 0;
  bc1.forEach((k, n) {
    final m = bc2[k] ?? 0;
    inter += n < m ? n : m;
    total += n;
  });
  for (final n in bc2.values) {
    total += n;
  }
  return 2 * inter / total;
}

void main() {
  final alltasks = File('rsc/tasklist_sorenson.txt').readAsStringSync(encoding: utf8).split('\n');
  final out = StringBuffer();
  for (final testtext in ['Primordial primes', 'Sunkist-Giuliani formula', 'Sieve of Euripides', 'Chowder numbers']) {
    final taskvalues = [for (final t in alltasks) (sorensonDice(testtext, t), t)];
    // value descending, ties by task text descending
    taskvalues.sort((a, b) {
      final c = b.$1.compareTo(a.$1);
      return c != 0 ? c : b.$2.compareTo(a.$2);
    });
    out.write('\n$testtext:\n');
    for (final (val, task) in taskvalues.take(5)) {
      out.write('  ${val.toStringAsFixed(6)}  $task\n');
    }
  }
  stdout.add(utf8.encode(out.toString()));
}
