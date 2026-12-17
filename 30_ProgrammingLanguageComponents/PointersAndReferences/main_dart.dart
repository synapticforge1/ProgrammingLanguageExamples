// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Cell {
  int value;
  Cell(this.value);
}

void foo(String s) => print(s);

void main() {
  final d = Cell(10);
  print(d.value);

  final b = <void Function(String)>[foo]; // a function reference in a list
  b[0]('foo');

  final variable = Cell(3);
  Cell? pointer = variable; // another reference to the same object
  print('var = ${variable.value}, *pointer = ${pointer.value}');
  pointer.value = 42;
  print('after *pointer = 42: var = ${variable.value}');
  final other = Cell(7);
  pointer = other;
  print('pointer rebound to other: *pointer = ${pointer.value}');

  final array = [1, 2, 3, 7];
  const offset = 3; // Dart has no pointer arithmetic: an index plays the offset
  print('element 4 through an array pointer: ${array[offset]}');

  final x = Cell(0);
  final alias = x;
  x.value = 5;
  print('alias of an object sees the change: ${alias.value}');

  final arr = [1, 2, 3];
  final same = arr;
  arr[0] = 99;
  final copy = List<int>.of(arr);
  arr[1] = 77;
  print('arr = ${arr.join(' ')}, alias = ${same.join(' ')}, copy = ${copy.join(' ')}');

  pointer = null;
  print('pointer is null: ${pointer == null}');
}
