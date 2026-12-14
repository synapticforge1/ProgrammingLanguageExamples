// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<int> encode(String msg, String symTable) {
  final output = <int>[];
  final s = symTable.split('');
  for (final c in msg.split('')) {
    final idx = s.indexOf(c);
    output.add(idx);
    s.removeAt(idx);
    s.insert(0, c);
  }
  return output;
}

String decode(List<int> idxs, String symTable) {
  final output = StringBuffer();
  final s = symTable.split('');
  for (final idx in idxs) {
    final c = s[idx];
    output.write(c);
    s.removeAt(idx);
    s.insert(0, c);
  }
  return output.toString();
}

void main() {
  const symTable = 'abcdefghijklmnopqrstuvwxyz';
  for (final s in ['broood', 'bananaaa', 'hiphophiphop']) {
    final encoded = encode(s, symTable);
    final decoded = decode(encoded, symTable);
    print("${"'$s'".padLeft(14)} encodes to $encoded, decodes back to '$decoded'");
    if (decoded != s) throw StateError('Whoops!');
  }
}
