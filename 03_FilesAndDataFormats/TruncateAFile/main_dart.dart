// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void truncateFile(String name, int newSize) {
  final file = File(name);
  if (!file.existsSync()) {
    print('File not found');
    return;
  }
  if (newSize >= file.lengthSync()) {
    print("Requested file size isn't less than existing size");
    return;
  }
  final raf = file.openSync(mode: FileMode.append);
  raf.truncateSync(newSize);
  raf.closeSync();
  print('Truncated test.txt to $newSize bytes');
}

// retries removal (Windows can briefly hold a deleted file)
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
  final path = 'work_dart/test.txt';
  File('rsc/test.txt').copySync(path);
  print('before: test.txt has ${File(path).lengthSync()} bytes');
  truncateFile(path, 10);
  print('after: test.txt has ${File(path).lengthSync()} bytes: ${File(path).readAsStringSync()}');
  truncateFile(path, 10);
  truncateFile('work_dart/missing.txt', 5);
  removeWork(work);
}
