// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_dart/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import 'dart:io';

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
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

void main() {
  final dir = Directory('work_dart');
  removeWork(dir);
  dir.createSync(recursive: true);
  final file = File('work_dart/filename.txt');

  file.writeAsStringSync('Old content, longer than the new text.');
  print('wrote filename.txt (${file.lengthSync()} bytes)');

  file.writeAsStringSync('Sample text.');
  print('overwrote filename.txt (${file.lengthSync()} bytes)');

  print('read back: ${file.readAsStringSync()}');
  removeWork(dir);
}
