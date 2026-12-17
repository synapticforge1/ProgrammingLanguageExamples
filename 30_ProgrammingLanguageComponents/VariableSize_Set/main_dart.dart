// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart variables have no chosen size: the typed-list classes give the size of their element type (bytesPerElement),
// and a complex number is two floats.
import 'dart:typed_data';

void main() {
  print("i: ${Int64List.bytesPerElement} bytes"); // int is 64 bits
  print("r: ${Uint32List.bytesPerElement} bytes"); // a rune is a code point
  print("f: ${Float64List.bytesPerElement} bytes");
  print("c: ${2 * Float64List.bytesPerElement} bytes");
  print("iMin: ${Int8List.bytesPerElement} bytes");
  print("rMin: ${Uint8List.bytesPerElement} bytes");
  print("fMin: ${Float32List.bytesPerElement} bytes");
  print("cMin: ${2 * Float32List.bytesPerElement} bytes");
}
