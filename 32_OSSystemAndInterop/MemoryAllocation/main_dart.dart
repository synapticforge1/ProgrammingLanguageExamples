// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Garbage collected: allocation is new/array creation, and releasing is dropping the last reference (the collector reclaims it later).
import 'dart:typed_data';

int sum(List<int> a) => a.fold(0, (s, x) => s + x);

void main() {
  Int32List? ints = Int32List(10);
  for (var i = 0; i < 10; i++) {
    ints[i] = i * i;
  }
  print('heap: 10 ints filled with i*i, sum = ${sum(ints)}');

  final bigger = Int32List(11); // a new, larger array; the old one becomes garbage
  bigger.setRange(0, 10, ints);
  bigger[10] = 100;
  ints = bigger;
  print('heap: grown to ${ints.length} ints, last = ${ints[10]}, sum = ${sum(ints)}');

  Int32List? zeroed = Int32List(10); // zero-filled
  print('heap: zeroed 10 ints, sum = ${sum(zeroed)}');

  var s = 0; // locals live in the stack frame
  for (var i = 0; i < 10; i++) {
    s += i * 3;
  }
  print('stack: 10 ints filled with i*3, sum = $s');

  ints = null;
  zeroed = null; // drop the references
  print('released');
}
