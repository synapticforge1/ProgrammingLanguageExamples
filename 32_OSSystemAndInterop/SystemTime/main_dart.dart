// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import 'dart:io';

void main() {
  final now = DateTime.now().toUtc();
  stderr.writeln('${now.toString().substring(0, 19)} UTC'); // without the fraction of a second
  print('System time read: year >= 2025: ${now.year >= 2025}');
}
