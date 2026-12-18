// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

void main() {
  // Read the whole file as one string (UTF-8).
  final content = File('rsc/input.txt').readAsStringSync(encoding: utf8);
  print(content);
}
