// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

String strippedCtl(String s) =>
    String.fromCharCodes(s.runes.where((c) => 31 < c && c != 127));

String stripped(String s) =>
    String.fromCharCodes(s.runes.where((c) => 31 < c && c < 127));

void main() {
  const s = "\ba\x00b\n\rc\fd\u00c3";
  stdout.add(utf8.encode("${strippedCtl(s)}\n"));
  stdout.add(utf8.encode("${stripped(s)}\n"));
}
