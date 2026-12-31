// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The three rectangle loops count steps like the solution's trapezium loop: adding h to x again and again drifts and drops the last step on some intervals.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
import Foundation

public enum IntegrationType : String, CaseIterable {
  case rectangularLeft = "leftRect"
  case rectangularMidpoint = "midRect"
  case rectangularRight = "rightRect"
  case trapezium
  case simpson
}

public func integrate(
  from: Double,
  to: Double,
  n: Int,
  using: IntegrationType = .simpson,
  f: (Double) -> Double
) -> Double {
  let integrationFunc: (Double, Double, Int, (Double) -> Double) -> Double

  switch using {
  case .rectangularLeft:
    integrationFunc = integrateRectL
  case .rectangularRight:
    integrationFunc = integrateRectR
  case .rectangularMidpoint:
    integrationFunc = integrateRectMid
  case .trapezium:
    integrationFunc = integrateTrapezium
  case .simpson:
    integrationFunc = integrateSimpson
  }

  return integrationFunc(from, to, n, f)
}

private func integrateRectL(from: Double, to: Double, n: Int, f: (Double) -> Double) -> Double {
  let h = (to - from) / Double(n)
  var sum = 0.0

  for i in 0..<n {
    sum += f(from + Double(i) * h)
  }

  return h * sum
}

private func integrateRectR(from: Double, to: Double, n: Int, f: (Double) -> Double) -> Double {
  let h = (to - from) / Double(n)
  var sum = 0.0

  for i in 0..<n {
    sum += f(from + Double(i) * h + h)
  }

  return h * sum
}

private func integrateRectMid(from: Double, to: Double, n: Int, f: (Double) -> Double) -> Double {
  let h = (to - from) / Double(n)
  var sum = 0.0

  for i in 0..<n {
    sum += f(from + Double(i) * h + h / 2.0)
  }

  return h * sum
}

private func integrateTrapezium(from: Double, to: Double, n: Int, f: (Double) -> Double) -> Double {
  let h = (to - from) / Double(n)
  var sum = f(from) + f(to)

  for i in 1..<n {
    sum += 2 * f(from + Double(i) * h)
  }

  return h * sum / 2
}

private func integrateSimpson(from: Double, to: Double, n: Int, f: (Double) -> Double) -> Double {
  let h = (to - from) / Double(n)
  var sum1 = 0.0
  var sum2 = 0.0

  for i in 0..<n {
    sum1 += f(from + h * Double(i) + h / 2.0)
  }

  for i in 1..<n {
    sum2 += f(from + h * Double(i))
  }

  return h / 6.0 * (f(from) + f(to) + 4.0 * sum1 + 2.0 * sum2)
}

func test(_ name: String, from: Double, to: Double, n: Int, f: (Double) -> Double) {
  for note in ["steps", "steps and fractions"] {
    for type in IntegrationType.allCases {
      let result = integrate(from: from, to: to, n: n, using: type, f: f)
      print("\(name) integrated using \(type.rawValue)")
      print("  from " + String(format: "%.1f to %.1f", from, to) + " (\(n) \(note)) = " + String(format: "%.7f", result))
    }
  }
}

test("cube", from: 0, to: 1, n: 100, f: { pow($0, 3) })
test("reciprocal", from: 1, to: 100, n: 1000, f: { 1 / $0 })
test("identity", from: 0, to: 5_000, n: 5_000_000, f: { $0 })
test("identity", from: 0, to: 6_000, n: 6_000_000, f: { $0 })
