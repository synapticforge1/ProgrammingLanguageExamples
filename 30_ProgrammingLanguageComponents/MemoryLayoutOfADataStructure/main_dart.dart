// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no struct layout or bit fields, so the pins are packed into a Uint16List element, whose size is real memory.
import 'dart:typed_data';

const names = ['CD', 'RD', 'TD', 'DTR', 'SG', 'DSR', 'RTS', 'CTS', 'RI'];

void main() {
  final word = Uint16List(1);
  word[0] = (1 << 8) | (1 << 2) | (1 << 0); // RI, TD, CD
  print('RS-232 9-pin plug as a Dart Uint16List element, one bit per pin');
  print('size: ${word.lengthInBytes} bytes');
  print('word: 0x${word[0].toRadixString(16).padLeft(4, '0')}');
  print([for (var i = 0; i < names.length; i++) '${names[i]}=${(word[0] >> i) & 1}'].join(' '));
}
