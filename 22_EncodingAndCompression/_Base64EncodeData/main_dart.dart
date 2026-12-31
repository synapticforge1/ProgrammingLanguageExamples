// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

void main() {
  final bytes = File('rsc/favicon.ico').readAsBytesSync();
  print(base64Encode(bytes));
}
