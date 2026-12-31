// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (Double coefficients instead of Int). See ATTRIBUTION.md.
protocol Dividable {
  static func / (lhs: Self, rhs: Self) -> Self
}

extension Double: Dividable { }

struct Solution<T> {
  var quotient: [T]
  var remainder: [T]
}

func polyDegree<T: SignedNumeric>(_ p: [T]) -> Int {
  for i in stride(from: p.count - 1, through: 0, by: -1) where p[i] != 0 {
    return i
  }

  return Int.min
}

func polyShiftRight<T: SignedNumeric>(p: [T], places: Int) -> [T] {
  guard places > 0 else {
    return p
  }

  let deg = polyDegree(p)

  assert(deg + places < p.count, "Number of places to shift too large")

  var res = p

  for i in stride(from: deg, through: 0, by: -1) {
    res[i + places] = res[i]
    res[i] = 0
  }

  return res
}

func polyMul<T: SignedNumeric>(_ p: inout [T], by: T) {
  for i in 0..<p.count {
    p[i] *= by
  }
}

func polySub<T: SignedNumeric>(_ p: inout [T], by: [T]) {
  for i in 0..<p.count {
    p[i] -= by[i]
  }
}

func polyLongDiv<T: SignedNumeric & Dividable>(numerator n: [T], denominator d: [T]) -> Solution<T>? {
  guard n.count == d.count else {
    return nil
  }

  var nDeg = polyDegree(n)
  let dDeg = polyDegree(d)

  guard dDeg >= 0, nDeg >= dDeg else {
    return nil
  }

  var n2 = n
  var quo = [T](repeating: 0, count: n.count)

  while nDeg >= dDeg {
    let i = nDeg - dDeg
    var d2 = polyShiftRight(p: d, places: i)

    quo[i] = n2[nDeg] / d2[nDeg]

    polyMul(&d2, by: quo[i])
    polySub(&n2, by: d2)

    nDeg = polyDegree(n2)
  }

  return Solution(quotient: quo, remainder: n2)
}

// the coefficients up to the degree as a list; a whole Double prints with ".0"
func polyList(_ p: [Double]) -> String {
  return "\(Array(p.prefix(max(polyDegree(p), -1) + 1)))"
}

let n: [Double] = [-42, 0, -12, 1]
let d: [Double] = [-3, 1, 0, 0]

print("POLYNOMIAL LONG DIVISION")
print("  \(n.map { Int($0) }) / \(d.map { Int($0) }) =")

guard let sol = polyLongDiv(numerator: n, denominator: d) else {
  fatalError()
}

print(" \(polyList(sol.quotient)) remainder \(polyList(sol.remainder))")
