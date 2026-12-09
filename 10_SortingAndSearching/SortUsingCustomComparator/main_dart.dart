// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final strings = ['Here', 'are', 'some', 'sample', 'strings', 'to', 'be', 'sorted'];
  strings.sort((l, r) {
    if (l.length != r.length) return r.length.compareTo(l.length);
    return l.toLowerCase().compareTo(r.toLowerCase());
  });
  print(strings.join(' '));
}
