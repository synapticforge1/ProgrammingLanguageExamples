// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import Foundation

extension FloatingPoint where Self: ExpressibleByFloatLiteral {
  @inlinable
  public func power(_ e: Int) -> Self {
    var res = Self(1)

    for _ in 0..<e {
      res *= self
    }

    return res
  }

  @inlinable
  public func root(n: Int, epsilon: Self = 2.220446049250313e-16) -> Self {
    var d = Self(0)
    var res = Self(1)

    guard self != 0 else {
      return 0
    }

    guard n >= 1 else {
      return .nan
    }

    repeat {
      d = (self / res.power(n - 1) - res) / Self(n)
      res += d
    } while d >= epsilon * 10 || d <= -epsilon * 10

    return res
  }
}

func rootName(_ n: Int) -> String {
  switch n {
  case 1: return "identity"
  case 2: return "square root"
  case 3: return "cube root"
  default: return "\(n)th root"
  }
}

print("Nth Root:")
print(String(repeating: "-", count: 50))
for (precision, n, x) in [(10, 5, 34), (20, 10, 42), (30, 2, 5)] {
  let desc = "\(rootName(n)) of \(x) at precision \(precision)"
  let result = String(format: "%.\(precision)f", Double(x).root(n: n))
  print(desc.padding(toLength: 40, withPad: " ", startingAt: 0) + " -> " + result)
}
