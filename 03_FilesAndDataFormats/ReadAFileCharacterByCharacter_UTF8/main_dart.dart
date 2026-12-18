// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

void main() {
  final out = StringBuffer();
  try {
    final text = File('rsc/input.txt').readAsStringSync(encoding: utf8);
    // runes are whole Unicode code points, as in the Python's read(1) on a UTF-8 text file
    for (final rune in text.runes) {
      out.writeln(String.fromCharCode(rune));
    }
  } on FileSystemException catch (e) {
    out.writeln('An error occurred: ${e.message}');
  }
  stdout.add(utf8.encode(out.toString()));
}
