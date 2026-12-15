// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  final rawText = File('rsc/Traceback.txt').readAsStringSync().replaceAll('\r\n', '\n');
  for (final p in rawText.split('\n\n')) {
    if (p.contains('SystemError')) {
      final index = p.indexOf('Traceback (most recent call last):');
      if (index != -1) {
        print(p.substring(index));
        print('----------------');
      }
    }
  }
}
