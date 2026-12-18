// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_dart/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
import 'dart:io';

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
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

void removeLines(String fileName, int startLine, int numLines) {
  if (fileName.isEmpty || startLine < 1 || numLines < 1) {
    throw ArgumentError('Invalid input parameters');
  }
  final f = File(fileName);
  if (!f.existsSync()) {
    print('${f.uri.pathSegments.last} does not exist');
    return;
  }
  final lines = f.readAsLinesSync();
  final size = lines.length;
  if (startLine > size) {
    print('The starting line is beyond the length of the file');
    return;
  }
  var n = numLines;
  if (startLine + numLines - 1 > size) {
    print('Attempting to remove some lines which are beyond the end of the file');
    n = size - startLine + 1;
  }
  final kept = [...lines.take(startLine - 1), ...lines.skip(startLine + n - 1)];
  f.writeAsStringSync(kept.map((l) => '$l\n').join());
}

void printFile(String fileName, String message) {
  final f = File(fileName);
  if (!f.existsSync()) {
    print('${f.uri.pathSegments.last} does not exist');
    return;
  }
  print('\nContents of ${f.uri.pathSegments.last} $message:');
  for (final line in f.readAsLinesSync()) {
    print(line.trim());
  }
}

void main() {
  removeWork();
  Directory('work_dart').createSync(recursive: true);
  const path = 'work_dart/input.txt';
  File('rsc/input_original.txt').copySync(path);
  printFile(path, 'before removal');
  removeLines(path, 2, 3);
  printFile(path, 'after removal of 3 lines starting from the second');
  removeWork();
}
