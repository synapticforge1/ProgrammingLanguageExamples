// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String makeList(String separator) {
  var counter = 1;

  String makeItem(String item) {
    final result = '$counter$separator$item\n';
    counter += 1;
    return result;
  }

  return makeItem('first') + makeItem('second') + makeItem('third');
}

void main() {
  print(makeList('. '));
}
