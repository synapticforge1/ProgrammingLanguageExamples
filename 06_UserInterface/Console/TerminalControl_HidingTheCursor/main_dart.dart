// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  stdout.write("\x1b[?25l\n"); // hide
  stdout.write("\x1b[?25h\n"); // show
}
