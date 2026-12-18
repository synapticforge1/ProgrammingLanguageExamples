// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_dart/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
import 'dart:io';

// Windows can briefly hold a deleted file, so removal retries.
void removeWork(Directory work) {
  for (var i = 0; i < 50; i++) {
    try {
      if (work.existsSync()) work.deleteSync(recursive: true);
    } on FileSystemException {}
    if (gone(work)) return;
    sleep(const Duration(milliseconds: 20));
  }
  throw FileSystemException('cannot remove', work.path);
}

// While a delete is pending, Windows can refuse even the existence check: count that as "still there".
bool gone(Directory d) {
  try {
    return !d.existsSync();
  } on FileSystemException {
    return false;
  }
}

String sumRow(List<String> row) {
  var total = 0;
  for (final x in row) {
    final n = int.tryParse(x);
    if (n == null) return 'NA';
    total += n;
  }
  return total.toString();
}

void main() {
  final work = Directory('work_dart');
  removeWork(work);
  work.createSync(recursive: true);
  File('rsc/data.csv').copySync('work_dart/data.csv');

  final rows = File('work_dart/data.csv')
      .readAsLinesSync()
      .where((l) => l.isNotEmpty)
      .map((l) => l.split(',').map((c) => c.trim()).toList())
      .toList();
  rows[0].add('SUM');
  for (var i = 1; i < rows.length; i++) {
    rows[i].add(sumRow(rows[i]));
  }
  File('work_dart/data_revised.csv').writeAsStringSync(rows.map((r) => '${r.join(',')}\n').join());

  stdout.write(File('work_dart/data_revised.csv').readAsStringSync());
  removeWork(work);
}
