// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
arrLength(arr) {
  return arr.length;
}

main() {
  var array = ['foo', 'bar', 'baz', 'biff'];
  print('the array has ${arrLength(array)} elements');
}
