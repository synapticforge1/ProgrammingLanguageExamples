// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func disjointOrder<T: Hashable>(m: [T], n: [T]) -> [T] {
  let replaceCounts = n.reduce(into: [T: Int](), { $0[$1, default: 0] += 1 })
  let reduced = m.reduce(into: ([T](), n, replaceCounts), {cur, el in
    cur.0.append(cur.2[el, default: 0] > 0 ? cur.1.removeFirst() : el)
    cur.2[el]? -= 1
  })

  return reduced.0
}

// whitespace-separated words if the text has a space, else single characters
func toks(_ s: String) -> [String] {
  if s.contains(" ") { return s.split(separator: " ").map(String.init) }
  return s.map { String($0) }
}

func pad(_ s: String, _ n: Int) -> String {
  s.count >= n ? s : s + String(repeating: " ", count: n - s.count)
}

let cases: [(String, String)] = [
  ("the cat sat on the mat", "mat cat"), ("the cat sat on the mat", "cat mat"),
  ("ABCABCABC", "CACA"), ("ABCABDABE", "EADA"), ("AB", "B"), ("AB", "BA"), ("ABBA", "BA"),
  ("", ""), ("A", "A"), ("AB", ""), ("ABBA", "AB"), ("ABAB", "AB"), ("ABAB", "BABA"),
  ("ABCCBA", "ACAC"), ("ABCCBA", "CACA"),
]
for (ds, iss) in cases {
  let m = toks(ds)
  let n = toks(iss)
  let a = pad("'" + m.joined(separator: " ") + "'", 24)
  let b = pad("'" + n.joined(separator: " ") + "'", 9)
  print("Data M: \(a) Order N: \(b) -> M' '\(disjointOrder(m: m, n: n).joined(separator: " "))'")
}
