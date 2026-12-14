// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

/// Encodes a Unicode code point to UTF-8 bytes.
List<int> utf8Encode(int codePoint) => utf8.encode(String.fromCharCode(codePoint));

/// Decodes UTF-8 bytes back to a Unicode code point.
int utf8Decode(List<int> bytes) => utf8.decode(bytes).runes.first;

// Dart has no Unicode character names in its standard library.
const unicodeNames = <int, String>{
  0x0041: 'LATIN CAPITAL LETTER A',
  0x00F6: 'LATIN SMALL LETTER O WITH DIAERESIS',
  0x0416: 'CYRILLIC CAPITAL LETTER ZHE',
  0x20AC: 'EURO SIGN',
  0x1D11E: 'MUSICAL SYMBOL G CLEF',
};

void main() {
  const codePoints = [0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E];
  final lines = StringBuffer();
  lines.writeln('Char  Name                                 Unicode  UTF-8         Decoded');
  for (final cp in codePoints) {
    final char = String.fromCharCode(cp);
    final name = unicodeNames[cp] ?? '';
    final unicodeHex = 'U+${cp.toRadixString(16).toUpperCase().padLeft(5, '0')}';
    final bytes = utf8Encode(cp);
    final utf8Hex = bytes.map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0')).join(' ');
    final decodedCp = utf8Decode(bytes);
    final n = cp <= 0xFFFF ? 4 : 5;
    final m = decodedCp <= 0xFFFF ? 12 : 11;
    lines.writeln('$char${' ' * (n - 1)}  ${name.padRight(35)}  $unicodeHex  ${utf8Hex.padRight(m)}  ${String.fromCharCode(decodedCp)}');
  }
  // write UTF-8 bytes whatever the console code page is
  stdout.add(utf8.encode(lines.toString()));
}
