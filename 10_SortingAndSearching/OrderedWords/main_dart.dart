// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

bool isOrdered(String w) {
  for (var i = 1; i < w.length; i++) {
    if (w.codeUnitAt(i - 1) > w.codeUnitAt(i)) return false;
  }
  return true;
}

void main() {
  final f = File('rsc/unixdict.txt');
  if (!f.existsSync()) {
    print('Error: Could not find the file at rsc/unixdict.txt');
    return;
  }
  var maxLen = 0;
  var res = <String>[];
  for (final w in f.readAsStringSync().split(RegExp(r'\s+'))) {
    if (w.isEmpty || !isOrdered(w)) continue;
    if (w.length > maxLen) {
      maxLen = w.length;
      res = [];
    }
    if (w.length == maxLen) res.add(w);
  }
  print(res.join('\n'));
}
