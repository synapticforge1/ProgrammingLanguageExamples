// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Dart checks assert only when asserts are enabled (dart run --enable-asserts); plain dart run skips it.
main() {
  var i = 42;
  assert( i == 42 );
  print('Assertion passed: the value is 42');
}
