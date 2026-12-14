// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_cs.cs (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<int> compress(String uncompressed) {
  // Build the dictionary.
  final dictionary = <String, int>{};
  for (var i = 0; i < 256; i++) {
    dictionary[String.fromCharCode(i)] = i;
  }

  var w = '';
  final result = <int>[];
  for (final c in uncompressed.split('')) {
    final wc = w + c;
    if (dictionary.containsKey(wc)) {
      w = wc;
    } else {
      result.add(dictionary[w]!);
      // Add wc to the dictionary.
      dictionary[wc] = dictionary.length;
      w = c;
    }
  }

  // Output the code for w.
  if (w.isNotEmpty) {
    result.add(dictionary[w]!);
  }
  return result;
}

String decompress(List<int> compressed) {
  // Build the dictionary.
  final dictionary = <int, String>{};
  for (var i = 0; i < 256; i++) {
    dictionary[i] = String.fromCharCode(i);
  }

  var w = dictionary[compressed[0]]!;
  final result = StringBuffer(w);
  for (final k in compressed.sublist(1)) {
    String entry;
    if (dictionary.containsKey(k)) {
      entry = dictionary[k]!;
    } else if (k == dictionary.length) {
      entry = w + w[0];
    } else {
      throw ArgumentError('Bad compressed k: $k');
    }
    result.write(entry);

    // Add w+entry[0] to the dictionary.
    dictionary[dictionary.length] = w + entry[0];
    w = entry;
  }
  return result.toString();
}

void main() {
  final compressed = compress('TOBEORNOTTOBEORTOBEORNOT');
  print(compressed);
  print(decompress(compressed));
}
