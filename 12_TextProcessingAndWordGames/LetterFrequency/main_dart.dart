// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

List<int> countLetters(String path) {
  final results = List<int>.filled(26, 0);
  for (final unit in File(path).readAsStringSync().toLowerCase().codeUnits) {
    if (unit >= 97 && unit <= 122) {
      results[unit - 97]++;
    }
  }
  return results;
}

void main() {
  final counts = countLetters('rsc/unixdict.txt');
  for (var i = 0; i < counts.length; i++) {
    print('${String.fromCharCode(97 + i)}=${counts[i]}');
  }
}
