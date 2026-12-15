// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
import 'dart:io';

void main() {
  final now = DateTime.now();
  stderr.writeln(now);
  print('System time read: year >= 2025: ${now.year >= 2025}');
}
