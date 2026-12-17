// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void show(Object example1, double example2, bool example3, String example4) {
  print('$example1 $example2 ${example3 ? "True" : "False"} $example4');
}

void main() {
  Object example1 = 3; // Object can refer to a value of any type
  var example2 = 3.0;
  var example3 = true;
  var example4 = 'hello';
  show(example1, example2, example3, example4);

  example1 = 'goodbye';
  show(example1, example2, example3, example4);
}
