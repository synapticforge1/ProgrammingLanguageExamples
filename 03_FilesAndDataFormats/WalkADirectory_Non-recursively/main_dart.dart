// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  final names = Directory('rsc')
      .listSync()
      .map((e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last)
      .where((n) => n.endsWith('.mp3'))
      .toList();
  names.sort(); // String compareTo: UTF-16 code unit order
  for (final n in names) {
    print(n);
  }
}
