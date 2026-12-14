// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String getCode(String c) {
  const map = {
    'B': '1', 'F': '1', 'P': '1', 'V': '1',
    'C': '2', 'G': '2', 'J': '2', 'K': '2', 'Q': '2', 'S': '2', 'X': '2', 'Z': '2',
    'D': '3', 'T': '3',
    'L': '4',
    'M': '5', 'N': '5',
    'R': '6',
    'H': '-', 'W': '-',
  };
  return map[c] ?? '';
}

String soundex(String s) {
  if (s.isEmpty) return '';
  final result = StringBuffer(s[0].toUpperCase());
  var prev = getCode(s[0].toUpperCase());
  var count = 1;
  for (var i = 1; i < s.length; i++) {
    if (count == 4) break;
    final curr = getCode(s[i].toUpperCase());
    if (curr != '' && curr != '-' && curr != prev) {
      result.write(curr);
      count++;
    }
    if (curr != '-') prev = curr;
  }
  return result.toString().padRight(4, '0').substring(0, 4);
}

void main() {
  const pairs = [
    ['Ashcraft', 'A261'], ['Ashcroft', 'A261'], ['Gauss', 'G200'], ['Ghosh', 'G200'],
    ['Hilbert', 'H416'], ['Heilbronn', 'H416'], ['Lee', 'L000'], ['Lloyd', 'L300'],
    ['Moses', 'M220'], ['Pfister', 'P236'], ['Robert', 'R163'], ['Rupert', 'R163'],
    ['Rubin', 'R150'], ['Tymczak', 'T522'], ['Soundex', 'S532'], ['Example', 'E251'],
  ];
  for (final p in pairs) {
    print('${p[0].padRight(9)} -> ${p[1]} -> ${soundex(p[0]) == p[1]}');
  }
}
