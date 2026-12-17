// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC solution; Triples2 (a lazy sequence) and Triples3 (filter a product) are added.
typealias F1 = (Int) -> [(Int, Int, Int)]
typealias F2 = (Int) -> Bool

func pythagoreanTriples(n: Int) -> [(Int, Int, Int)] {
  (1...n).flatMap({x in
    (x...n).flatMap({y in
      (y...n).filter({z in
        x * x + y * y == z * z
      } as F2).map({ (x, y, $0) })
    } as F1)
  } as F1)
}

func show(_ label: String, _ ts: [(Int, Int, Int)]) {
  print("\(label): [" + ts.map { "(\($0.0), \($0.1), \($0.2))" }.joined(separator: ", ") + "]")
}

let n = 20
show("Triples1", pythagoreanTriples(n: n))

let lazyTriples = (1...n).lazy.flatMap { x in
  (x...n).lazy.flatMap { y in
    (y...n).lazy.filter { z in x * x + y * y == z * z }.map { z in (x, y, z) }
  }
}
show("Triples2", Array(lazyTriples))

var all: [(Int, Int, Int)] = []
for a in 1...n { for b in 1...n { for c in 1...n { all.append((a, b, c)) } } }
show("Triples3", all.filter { $0.0 * $0.0 + $0.1 * $0.1 == $0.2 * $0.2 && $0.0 <= $0.1 && $0.1 <= $0.2 })
