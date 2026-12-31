// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String duration(int seconds) {
  final t = <int>[];
  for (final dm in [60, 60, 24, 7]) {
    t.add(seconds % dm);
    seconds ~/= dm;
  }
  t.add(seconds);
  const units = ['wk', 'd', 'hr', 'min', 'sec'];
  final parts = <String>[];
  final r = t.reversed.toList();
  for (var i = 0; i < r.length; i++) {
    if (r[i] != 0) parts.add('${r[i]} ${units[i]}');
  }
  return parts.join(', ');
}

void main() {
  for (final seconds in [7259, 86400, 6000000]) {
    print('${seconds.toString().padLeft(7)} sec = ${duration(seconds)}');
  }
}
