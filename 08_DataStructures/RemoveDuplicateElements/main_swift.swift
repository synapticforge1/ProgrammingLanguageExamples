// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// An element is either an integer or a string (the shared data mixes both).
enum Item: Hashable {
  case num(Int)
  case str(String)

  var text: String {
    switch self {
    case .num(let n): return String(n)
    case .str(let s): return "'" + s + "'"
    }
  }
}

func uniq<T: Hashable>(_ lst: [T]) -> [T] {
  var seen = Set<T>(minimumCapacity: lst.count)
  return lst.filter { x in
    let unseen = !seen.contains(x)
    seen.insert(x)
    return unseen
  }
}

let items: [Item] = [.num(1), .num(2), .num(3), .str("a"), .str("b"), .str("c"),
                     .num(2), .num(3), .num(4), .str("b"), .str("c"), .str("d")]
print("[" + uniq(items).map { $0.text }.joined(separator: ", ") + "]")
