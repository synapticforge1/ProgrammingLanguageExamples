// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
String capitalize(String string) {
  if (string.isEmpty) {
    return string;
  }
  return string[0].toUpperCase() + string.substring(1).toLowerCase();
}

String swapcase(String s) => s.split('').map((c) => c == c.toUpperCase() ? c.toLowerCase() : c.toUpperCase()).join();

// like Python's str.title(): a letter after a non-letter starts a word
String title(String s) =>
    s.replaceAllMapped(RegExp(r'[A-Za-z]+'), (m) => capitalize(m[0]!));

// like Python's string.capwords(): capitalize each space-separated word
String capwords(String s) => s.split(' ').map(capitalize).join(' ');

void main() {
  var s = 'alphaBETA';
  print(s.toUpperCase());
  print(s.toLowerCase());
  print(swapcase(s));
  print(capitalize('fOo bAR'));
  print(title('fOo bAR'));
  print(capwords('fOo bAR'));
  print(title("foo's bar"));
  print(capwords("foo's bar"));
}
