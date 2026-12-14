// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.

abstract class HuffmanTree {
  final int frequency; // the frequency of this tree
  final String key; // first symbol of this tree: the tie-break
  HuffmanTree(this.frequency, this.key);

  // compares on the frequency, then on the first symbol
  int compareTo(HuffmanTree tree) {
    if (frequency != tree.frequency) return frequency - tree.frequency;
    return key.compareTo(tree.key);
  }
}

class HuffmanLeaf extends HuffmanTree {
  final String value; // the character this leaf represents
  HuffmanLeaf(int freq, String val)
      : value = val,
        super(freq, val);
}

class HuffmanNode extends HuffmanTree {
  final HuffmanTree left, right; // subtrees
  HuffmanNode(HuffmanTree l, HuffmanTree r)
      : left = l,
        right = r,
        super(l.frequency + r.frequency, l.key);
}

HuffmanTree buildTree(Map<String, int> charFreqs) {
  // a queue kept in order: the first element is the least tree
  final trees = <HuffmanTree>[];
  charFreqs.forEach((c, f) => trees.add(HuffmanLeaf(f, c)));
  trees.sort((a, b) => a.compareTo(b));

  // loop until there is only one tree left
  while (trees.length > 1) {
    // two trees with least frequency
    final a = trees.removeAt(0);
    final b = trees.removeAt(0);

    // put into new node and re-insert into queue
    trees.add(HuffmanNode(a, b));
    trees.sort((x, y) => x.compareTo(y));
  }
  return trees.removeAt(0);
}

void collectCodes(HuffmanTree tree, String prefix, List<List<String>> table) {
  if (tree is HuffmanLeaf) {
    // record character, frequency, and code for this leaf (which is just the prefix)
    table.add([tree.value, '${tree.frequency}', prefix]);
  } else if (tree is HuffmanNode) {
    collectCodes(tree.left, prefix + '0', table);
    collectCodes(tree.right, prefix + '1', table);
  }
}

void main() {
  const test = 'this is an example for huffman encoding';

  // read each character and record the frequencies
  final charFreqs = <String, int>{};
  for (final c in test.split('')) {
    charFreqs[c] = (charFreqs[c] ?? 0) + 1;
  }

  // build tree
  final tree = buildTree(charFreqs);

  // collect the codes, shortest first, then by symbol
  final table = <List<String>>[];
  collectCodes(tree, '', table);
  table.sort((x, y) => x[2].length != y[2].length
      ? x[2].length - y[2].length
      : x[0].compareTo(y[0]));

  // print out results
  print('Symbol\tWeight\tHuffman Code');
  for (final row in table) {
    print('${row[0]}\t\t${row[1]}\t\t${row[2]}');
  }
}
