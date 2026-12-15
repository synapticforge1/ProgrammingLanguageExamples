// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  final names = Directory('.').listSync().map((e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last).toList();
  names.sort(); // String compareTo: UTF-16 code unit order
  for (final n in names) {
    print(n);
  }
}
