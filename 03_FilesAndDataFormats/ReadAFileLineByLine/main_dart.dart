// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final lines = File('rsc/input.txt')
      .openRead()
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  await for (final line in lines) {
    print(line.trim());
  }
}
