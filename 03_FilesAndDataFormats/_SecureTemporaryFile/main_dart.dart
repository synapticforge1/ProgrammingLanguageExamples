// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no temporary-file call, only Directory.systemTemp.createTempSync (a private unique folder); the file is created exclusively inside it.
import 'dart:io';

void main() {
  final dir = Directory.systemTemp.createTempSync('example');
  final file = File('${dir.path}${Platform.pathSeparator}example.tmp');
  file.createSync(exclusive: true);
  print('Temporary file created exclusively - Exists: ${file.existsSync()}');
  file.writeAsStringSync('Hello, temporary file');
  print('Wrote and read back: ${file.readAsStringSync()}');
  file.deleteSync();
  dir.deleteSync();
  print('Cleanup Check - Exists: ${file.existsSync()}');
}
