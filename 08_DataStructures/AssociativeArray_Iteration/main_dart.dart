// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
  // A map literal is a LinkedHashMap: it iterates in insertion order.
  var myDict = {
    'hello': 13,
    'world': 31,
    '!': 71
  };

  // iterating over key-value pairs:
  myDict.forEach((key, value) => print('key = $key, value = $value'));

  // iterating over keys:
  for (var key in myDict.keys) {
    print('key = $key');
  }
  myDict.keys.forEach((key) => print('key = $key'));

  // iterating over values:
  myDict.values.forEach((value) => print('value = $value'));
}
