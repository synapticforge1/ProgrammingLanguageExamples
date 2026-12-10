// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for the shared subset order (Arrays instead of unordered Sets). See ATTRIBUTION.md.
func repr(_ r: [[Int]]) -> String {
    return "[" + r.map { "[" + $0.map { String($0) }.joined(separator: ", ") + "]" }.joined(separator: ", ") + "]"
}

func powersetFrom(_ elements: [Int]) -> [[Int]] {
  guard elements.count > 0 else {
    return [[]]
  }
  var powerset: [[Int]] = [[]]
  for element in elements {
    let text = repr(powerset)
    print("r: " + text + String(repeating: " ", count: max(0, 55 - text.count)) + " e: \(element)")
    for subset in powerset {
      powerset.append(subset + [element])
    }
  }
  return powerset
}

let s = [0, 1, 2, 3]
let r = powersetFrom(s)
print("\npowersetlist(\(repr([s]).dropFirst().dropLast())) =\n  \(repr(r))")
