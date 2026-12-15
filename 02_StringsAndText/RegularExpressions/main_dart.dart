// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Adapted from the Rosetta Code Dart solution (GFDL 1.3), updated for the shared test data (the RC example uses another task's pattern). See ATTRIBUTION.md.
void main() {
  String str = 'This is a string';

  if (RegExp(r'string$').hasMatch(str)) {
    print('Ends with string.');
  }

  str = str.replaceFirst(RegExp(r' a '), ' another ');
  print(str);
}
