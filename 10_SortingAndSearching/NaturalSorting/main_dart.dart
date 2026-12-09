// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_py.py (rewritten for the shared test data; not derived from the Rosetta Code Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

const acc = ["À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C", "È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I", "Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O", "Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y", "à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c", "è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i", "ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o", "ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y"];
const lig = ['Æ', 'AE', 'Ĳ', 'IJ', 'Œ', 'OE', 'æ', 'ae', 'ĳ', 'ij', 'œ', 'oe'];
const misc = ['ß', 'ss', 'ſ', 's', 'ʒ', 's'];

String replacePairs(String s, List<String> p) {
  for (var i = 0; i < p.length; i += 2) {
    s = s.replaceAll(p[i], p[i + 1]);
  }
  return s;
}

String selector1(String s) => s.replaceFirst(RegExp(r'^ +'), '');
String selector2(String s) => s.replaceAll(RegExp(r' {2,}'), ' ');
String selector3(String s) => s.replaceAll(RegExp(r'\s'), ' ');
String selector4(String s) => s.toLowerCase();
String selector5(String s) =>
    s.replaceAllMapped(RegExp(r'\d+'), (m) => m[0]!.padLeft(20, '0'));
String selector6(String s) {
  final l = s.toLowerCase();
  for (final p in ['the ', 'an ', 'a ']) {
    if (l.startsWith(p)) return s.substring(p.length);
  }
  return s;
}

String selector7(String s) => replacePairs(s, acc).toLowerCase();
String selector8(String s) => replacePairs(s, lig);
String selector9(String s) => replacePairs(s, misc);

String display(String s) => s
    .replaceAll('\t', r'\t')
    .replaceAll('\n', r'\n')
    .replaceAll('\u000b', r'\u000b')
    .replaceAll('\u000c', r'\u000c')
    .replaceAll('\r', r'\r');

void main() {
  final lists = <(List<String>, String Function(String))>[
    (['ignore leading spaces: 2-2', ' ignore leading spaces: 2-1', '  ignore leading spaces: 2+0', '   ignore leading spaces: 2+1'], selector1),
    (['ignore m.a.s spaces: 2-2', 'ignore m.a.s  spaces: 2-1', 'ignore m.a.s   spaces: 2+0', 'ignore m.a.s    spaces: 2+1'], selector2),
    (['Equiv. spaces: 3-3', 'Equiv.\rspaces: 3-2', 'Equiv.\fspaces: 3-1', 'Equiv.\u000bspaces: 3+0', 'Equiv.\nspaces: 3+1', 'Equiv.\tspaces: 3+2'], selector3),
    (['cASE INDEPENENT: 3-2', 'caSE INDEPENENT: 3-1', 'casE INDEPENENT: 3+0', 'case INDEPENENT: 3+1'], selector4),
    (['foo100bar99baz0.txt', 'foo100bar10baz0.txt', 'foo1000bar99baz10.txt', 'foo1000bar99baz9.txt'], selector5),
    (['The Wind in the Willows', 'The 40th step more', 'The 39 steps', 'Wanda'], selector6),
    (['Equiv. ý accents: 2-2', 'Equiv. Ý accents: 2-1', 'Equiv. y accents: 2+0', 'Equiv. Y accents: 2+1'], selector7),
    (['Ĳ ligatured ij', 'no ligature'], selector8),
    (['Start with an ʒ: 2-2', 'Start with an ſ: 2-1', 'Start with an ß: 2+0', 'Start with an s: 2+1'], selector9),
  ];
  final out = StringBuffer("The 9 string lists, sorted 'naturally':\n\n");
  for (var i = 0; i < lists.length; i++) {
    if (i > 0) out.write('\n');
    final (data, sel) = lists[i];
    final keyed = [for (final s in data) (sel(s), s)];
    keyed.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, s) in keyed) {
      out.write("'${i == 2 ? display(s) : s}'\n");
    }
  }
  stdout.add(utf8.encode(out.toString()));
}
