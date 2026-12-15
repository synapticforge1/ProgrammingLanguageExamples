// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

main() {
  for (var s in ['Hello, World!', 'møøse', '𝔘𝔫𝔦𝔠𝔬𝔡𝔢']) {
    var byteLength = utf8.encode(s).length;
    var charLength = s.runes.length; // s.length counts UTF-16 units
    stdout.add(utf8.encode('$s: $byteLength bytes, $charLength characters\n'));
  }
}
