// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String trString(String oldString, Map<String, Map<int, String>> repDict) {
  final seen = <String, int>{};
  final newChars = StringBuffer();
  for (final c in oldString.split('')) {
    final i = (seen[c] ?? 0) + 1;
    seen[c] = i;
    newChars.write(repDict[c]?[i] ?? c);
  }
  return newChars.toString();
}

void main() {
  final rep = {
    'a': {1: 'A', 2: 'B', 4: 'C', 5: 'D'},
    'b': {1: 'E'},
    'r': {2: 'F'},
  };
  print('abracadabra -> ${trString('abracadabra', rep)}');
}
