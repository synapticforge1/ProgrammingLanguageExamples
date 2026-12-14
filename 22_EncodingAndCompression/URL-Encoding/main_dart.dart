// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';

String encode(String s) {
  const hex = '0123456789ABCDEF';
  final out = StringBuffer();
  for (final c in utf8.encode(s)) {
    final alnum = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
    if (alnum) {
      out.writeCharCode(c);
    } else {
      out.write('%${hex[c >> 4]}${hex[c & 15]}');
    }
  }
  return out.toString();
}

void main() {
  print(encode('http://foo bar/'));
  print(encode("Hello, World! ~-._*'()+ é€"));
}
