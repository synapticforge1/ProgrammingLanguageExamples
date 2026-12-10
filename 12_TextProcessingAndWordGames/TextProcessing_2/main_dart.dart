// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  const path = 'rsc/readings.txt';
  var count = 0, invalid = 0, allGood = 0;
  final dateMap = <String, int>{}; // insertion ordered
  final rx = RegExp(r'\s+');
  for (final line in File(path).readAsLinesSync()) {
    count++;
    final fields = line.trim().split(rx);
    final date = fields[0];
    if (fields.length == 49) {
      dateMap[date] = (dateMap[date] ?? 0) + 1;
      var good = 0;
      for (var i = 2; i < fields.length; i += 2) {
        if (int.parse(fields[i]) >= 1) good++;
      }
      if (good == 24) allGood++;
    } else {
      invalid++;
    }
  }
  print('File = $path');
  print('\nDuplicated dates:');
  dateMap.forEach((k, v) {
    if (v > 1) print('  $k ($v times)');
  });
  print('\nTotal number of records   : $count');
  print('Number of invalid records : $invalid (${(invalid / count * 100.0).toStringAsFixed(2)}%)');
  print('Number which are all good : $allGood (${(allGood / count * 100.0).toStringAsFixed(2)}%)');
}
