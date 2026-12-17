// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const csv = "Character,Speech\n"
    "The multitude,The messiah! Show us the messiah!\n"
    "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
    "The multitude,Who are you?\n"
    "Brians mother,I'm his mother; that's who!\n"
    "The multitude,Behold his mother! Behold his mother!";

String row(String tag, String line) {
  final cells = line.split(',').map((cell) => '      <$tag>$cell</$tag>\n').join();
  return '    <TR>\n$cells    </TR>';
}

void main() {
  final lines = csv.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').split(RegExp(r'[\n\r]'));
  print('<TABLE border="1" summary="csv2html extra program output">\n  <THEAD bgcolor="yellow">\n'
      '${row('TH', lines[0])}\n  </THEAD>\n  <TBODY bgcolor="orange">\n'
      '${lines.skip(1).map((l) => row('TD', l)).join('\n')}\n  </TBODY>\n</TABLE>');
}
