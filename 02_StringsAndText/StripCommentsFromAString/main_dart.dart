// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String removeComments(String line, String sep) {
  for (final s in sep.split('')) {
    final i = line.indexOf(s);
    if (i >= 0) {
      line = line.substring(0, i);
    }
  }
  return line.trim();
}

void main() {
  print(removeComments('apples ; pears # and bananas', ';#'));
  print(removeComments('apples ; pears # and bananas', '!'));
}
