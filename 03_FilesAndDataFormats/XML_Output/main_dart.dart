// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's standard library has no XML writer, so the elements are written by hand with entity substitution.
String escapeText(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

String escapeAttribute(String s) => escapeText(s).replaceAll('"', '&quot;');

String charactersToXml(List<String> names, List<String> remarks) {
  final sb = StringBuffer('<CharacterRemarks>\n');
  for (var i = 0; i < names.length; i++) {
    sb.write('    <Character name="${escapeAttribute(names[i])}">${escapeText(remarks[i])}</Character>\n');
  }
  sb.write('</CharacterRemarks>');
  return sb.toString();
}

void main() {
  final names = ['April', "Tam O'Shanter", 'Emily'];
  final remarks = [
    "Bubbly: I'm > Tam and <= Emily",
    'Burns: "When chapman billies leave the street ..."',
    'Short & shrift',
  ];
  print(charactersToXml(names, remarks));
}
