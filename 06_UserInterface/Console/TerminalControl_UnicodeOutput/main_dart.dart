// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
import 'dart:convert';
import 'dart:io';

void main() {
  var loc = '';
  for (final name in ['LC_ALL', 'LC_CTYPE', 'LANG']) {
    final v = Platform.environment[name];
    if (v != null && v.isNotEmpty) {
      loc = v;
      break;
    }
  }
  if (!loc.toUpperCase().contains('UTF')) {
    stderr.writeln('Unicode support is not announced by the locale.');
  }
  stdout.add(utf8.encode('\u25b3\n'));
}
