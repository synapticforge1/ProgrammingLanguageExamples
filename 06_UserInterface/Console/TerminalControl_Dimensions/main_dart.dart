// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  var columns = 80; // fallback when stdout is not a console (D65)
  var rows = 25;
  if (stdout.hasTerminal) {
    columns = stdout.terminalColumns;
    rows = stdout.terminalLines;
  }
  print('($columns, $rows)');
}
