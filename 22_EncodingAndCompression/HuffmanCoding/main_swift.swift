// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (the original is Swift 2 syntax). See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.

indirect enum HuffmanTree {
  case leaf(Character, Int)
  case node(Int, Character, HuffmanTree, HuffmanTree)  // weight, first symbol, 0-subtree, 1-subtree

  var weight: Int {
    switch self {
    case let .leaf(_, w): return w
    case let .node(w, _, _, _): return w
    }
  }

  // first symbol of the tree: the tie-break
  var key: Character {
    switch self {
    case let .leaf(c, _): return c
    case let .node(_, k, _, _): return k
    }
  }

  func collectCodes(_ prefix: String, _ table: inout [(Character, Int, String)]) {
    switch self {
    case let .leaf(c, w):
      table.append((c, w, prefix))
    case let .node(_, _, l, r):
      l.collectCodes(prefix + "0", &table)
      r.collectCodes(prefix + "1", &table)
    }
  }
}

func buildTree(_ freqs: [(Character, Int)]) -> HuffmanTree {
  precondition(freqs.count > 0, "must contain at least one character")
  // trees sorted by increasing weight, then by first symbol
  func less(_ a: HuffmanTree, _ b: HuffmanTree) -> Bool {
    a.weight != b.weight ? a.weight < b.weight : a.key < b.key
  }
  var trees = freqs.map { HuffmanTree.leaf($0.0, $0.1) }
  trees.sort(by: less)

  while trees.count > 1 {
    // two trees of least weight
    let a = trees.removeFirst()
    let b = trees.removeFirst()
    // create node from two subtrees and put it back in order
    trees.append(.node(a.weight + b.weight, a.key, a, b))
    trees.sort(by: less)
  }
  return trees[0]
}

func getFreqs<S: Sequence>(_ seq: S) -> [(S.Element, Int)] where S.Element: Hashable {
  var freqs: [S.Element: Int] = [:]
  for c in seq {
    freqs[c] = (freqs[c] ?? 0) + 1
  }
  return Array(freqs).map { ($0.key, $0.value) }
}

let str = "this is an example for huffman encoding"
let charFreqs = getFreqs(str)
let tree = buildTree(charFreqs)

// collect the codes, shortest first, then by symbol
var table: [(Character, Int, String)] = []
tree.collectCodes("", &table)
table.sort { $0.2.count != $1.2.count ? $0.2.count < $1.2.count : $0.0 < $1.0 }

print("Symbol\tWeight\tHuffman Code")
for (c, w, code) in table {
  print("\(c)\t\t\(w)\t\t\(code)")
}
