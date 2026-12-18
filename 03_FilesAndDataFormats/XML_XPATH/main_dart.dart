// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's standard library has no XML parser (package:xml is not standard), so a small hand-written tag search
// (plain elements and attributes only) stands in for the three XPath queries.
import 'dart:io';

late String doc;

// Every start tag of an element called `tag`, in document order (the XPath //tag): the offset of its '<'.
List<int> findAll(String tag) {
  final found = <int>[];
  for (var p = doc.indexOf('<'); p != -1; p = doc.indexOf('<', p + 1)) {
    if (doc.startsWith(tag, p + 1) && ' >/\n\t\r'.contains(doc[p + 1 + tag.length])) found.add(p);
  }
  return found;
}

// The value of attribute `name` in the start tag at `open`.
String attribute(int open, String name) {
  final end = doc.indexOf('>', open);
  final key = ' $name="';
  final a = doc.indexOf(key, open);
  if (a == -1 || a > end) return '';
  return doc.substring(a + key.length, doc.indexOf('"', a + key.length));
}

// The text between the start tag at `open` and the next '<' (the text() of a leaf element).
String innerText(int open) {
  final from = doc.indexOf('>', open) + 1;
  return doc.substring(from, doc.indexOf('<', from));
}

void main() {
  doc = File('rsc/test3.xml').readAsStringSync();

  // //item[1]: the first item
  final item = findAll('item')[0];
  print('For the first item :  upc = ${attribute(item, 'upc')} and stock = ${attribute(item, 'stock')}');

  // //price/text()
  stdout.write('\nThe prices of each item are : ');
  for (final p in findAll('price')) {
    stdout.write('${innerText(p)}  ');
  }
  print('');

  // //name
  print('\nThe names of each item are as follows :');
  for (final n in findAll('name')) {
    print('  ${innerText(n)}');
  }
}
