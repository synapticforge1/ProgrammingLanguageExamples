// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no sizeof: the closest honest means is a typed list, whose elements have a fixed byte size
// (elementSizeInBytes) and whose lengthInBytes is the size of its data.
import 'dart:typed_data';

void show(String name, List<num> values, TypedData a) {
  print('$name length = ${values.length} \tSize = ${a.lengthInBytes} (element ${a.elementSizeInBytes} bytes)');
}

void main() {
  var a = Int32List.fromList([]);
  show('Int32List', [], a);
  var hello = 'hello world'.codeUnits;
  show('Uint8List (hello world)', hello, Uint8List.fromList(hello));
  var u = 'hello \u2641'.codeUnits;
  show('Uint16List (hello \u2641)', u, Uint16List.fromList(u));
  var five = [1, 2, 3, 4, 5];
  show('Int32List', five, Int32List.fromList(five));
  var d = Float64List.fromList([1.0, 2.0, 3.14]);
  show("Float64List", d, d);
}
