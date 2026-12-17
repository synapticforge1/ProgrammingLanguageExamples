// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    final f = File('notes.txt');
    if (f.existsSync()) {
      stdout.write(f.readAsStringSync());
    }
  } else {
    File('notes.txt').writeAsStringSync(
        '${DateTime.now().toIso8601String()}\n\t${args.join(' ')}\n',
        mode: FileMode.append);
  }
}
