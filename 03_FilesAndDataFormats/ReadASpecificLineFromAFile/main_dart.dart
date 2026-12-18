// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  try {
    final lines = File('rsc/input.txt').readAsLinesSync();
    if (lines.length < 7) {
      print('There are only ${lines.length} lines in the file');
    } else {
      final line7 = lines[6].trim();
      if (line7.isEmpty) {
        print('The seventh line is empty');
      } else {
        print('The seventh line is : $line7');
      }
    }
  } on PathNotFoundException {
    print("File 'input.txt' not found.");
  } on FileSystemException {
    print('An error occurred while reading the file.');
  }
}
