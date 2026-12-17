// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  stdout.write('\x1B[?1049h\x1B[H\n');
  stdout.write('Alternate buffer!\n');

  for (var i = 5; i > 0; i--) {
    stdout.write('Going back in: $i\n');
  }

  stdout.write('\x1B[?1049l\n');
}
