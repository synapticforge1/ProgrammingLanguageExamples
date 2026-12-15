// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String tf(bool b) => b ? 'True' : 'False';

void main() {
  const s1 = 'abracadabra';
  const s2 = 'abra';
  print('$s1 begins with $s2: ${tf(s1.startsWith(s2))}');
  print('$s1 ends with $s2: ${tf(s1.endsWith(s2))}');
  if (s1.contains(s2)) {
    final indices = <int>[];
    for (var i = 0; i < s1.length; i++) {
      if (s1.startsWith(s2, i)) {
        indices.add(i);
      }
    }
    print('$s1 contains $s2 at these indices: ${indices.join(', ')}');
  } else {
    print('$s1 does not contain $s2.');
  }
}
