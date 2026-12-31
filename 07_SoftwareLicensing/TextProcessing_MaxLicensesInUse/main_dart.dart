// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  var out = 0, maxOut = -1;
  var maxTimes = <String>[];
  for (final job in File('rsc/mlijobs.txt').readAsLinesSync()) {
    out += job.contains('OUT') ? 1 : -1;
    if (out > maxOut) {
      maxOut = out;
      maxTimes = [];
    }
    if (out == maxOut) {
      maxTimes.add(job.trim().split(RegExp(r'\s+'))[3]);
    }
  }
  print('Maximum simultaneous license use is $maxOut at the following times:');
  print('  ' + maxTimes.join('\n  '));
}
