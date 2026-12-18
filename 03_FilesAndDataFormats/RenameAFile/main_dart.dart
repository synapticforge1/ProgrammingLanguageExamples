// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_dart/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import 'dart:io';

void renameWithRetry(String from, String to, bool isDir) {
  for (var attempt = 0;; attempt++) {
    try {
      if (isDir) {
        Directory(from).renameSync(to);
      } else {
        File(from).renameSync(to);
      }
      return;
    } on FileSystemException {
      if (attempt >= 99) rethrow;
      sleep(const Duration(milliseconds: 20));
    }
  }
}

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
void removeWork() {
  final work = Directory('work_dart');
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
  removeWork();
  Directory('work_dart/docs').createSync(recursive: true);
  File('docs/input.txt').copySync('work_dart/docs/input.txt');

  renameWithRetry('work_dart/docs/input.txt', 'work_dart/docs/output.txt', false);
  print('Renamed docs/input.txt to docs/output.txt');
  renameWithRetry('work_dart/docs', 'work_dart/mydocs', true);
  print('Renamed docs to mydocs');
  print('mydocs/output.txt exists: ${File('work_dart/mydocs/output.txt').existsSync()}');
  removeWork();
  print('Filesystem root: skipped (needs administrator rights)');
}
