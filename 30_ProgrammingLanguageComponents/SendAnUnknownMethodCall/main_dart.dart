// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Uses dart:mirrors (available under "dart run", not in compiled programs) to invoke the method by its run-time name.
import 'dart:mirrors';

class Example {
  int foo(int x) => 42 + x;
}

void main() {
  var name = 'foo';
  var result = reflect(Example()).invoke(Symbol(name), [5]).reflectee;
  print(result); // 47
}
