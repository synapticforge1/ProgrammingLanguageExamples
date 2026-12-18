// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_dart/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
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

void main() {
  final work = Directory('work_dart');
  removeWork(work);
  work.createSync(recursive: true);
  final filePaths = ['output.txt'];
  final dirPaths = ['docs'];
  for (final path in dirPaths) {
    final d = Directory('work_dart/$path');
    if (!d.existsSync()) {
      d.createSync();
      print('$path successfully created');
    } else {
      print('$path already exists');
    }
  }
  for (final path in filePaths) {
    final f = File('work_dart/$path');
    if (!f.existsSync()) {
      f.createSync();
      print('$path successfully created');
    } else {
      print('$path already exists');
    }
  }
  print('Filesystem root skipped (D82): creating files there needs administrator rights');
  removeWork(work);
}
