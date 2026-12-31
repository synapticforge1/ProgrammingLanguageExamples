// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void subleq(List<int> a) {
  var i = 0;
  while (i >= 0) {
    if (a[i] == -1) {
      a[a[i + 1]] = stdin.readByteSync();
    } else if (a[i + 1] == -1) {
      stdout.write(String.fromCharCode(a[a[i]]));
    } else {
      a[a[i + 1]] -= a[a[i]];
      if (a[a[i + 1]] <= 0) {
        i = a[i + 2];
        continue;
      }
    }
    i += 3;
  }
}

void main() {
  // rsc/subleqCode.txt: the number of words, then the words
  final words = File('rsc/subleqCode.txt').readAsStringSync().trim().split(RegExp(r'\s+')).skip(1);
  subleq(words.map(int.parse).toList());
}
