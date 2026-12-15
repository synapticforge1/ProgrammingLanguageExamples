// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String multisplit(String text, List<String> sep) {
  final matches = <String>[];
  var lastmatch = 0;
  var i = 0;
  while (i < text.length) {
    var matched = false;
    for (var j = 0; j < sep.length; j++) {
      final s = sep[j];
      if (text.startsWith(s, i)) {
        if (i > lastmatch) {
          matches.add("'${text.substring(lastmatch, i)}'");
        }
        matches.add('($j, $i)');
        i += s.length;
        lastmatch = i;
        matched = true;
        break;
      }
    }
    if (!matched) i++;
  }
  if (i > lastmatch) {
    matches.add("'${text.substring(lastmatch, i)}'");
  }
  return '[${matches.join(', ')}]';
}

void main() {
  print(multisplit('a!===b=!=c', ['==', '!=', '=']));
  print(multisplit('a!===b=!=c', ['!=', '==', '=']));
}
