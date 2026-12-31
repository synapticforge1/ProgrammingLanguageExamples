// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
  let s = String(format: "%.14g", x)
  return s.contains(".") || s.contains("e") ? s : s + ".0"
}

struct Vector<T: Numeric> {
  var x: T
  var y: T

  func prettyPrinted() -> String where T == Double {
    return "Vector(slope=\(fmt(y / x)), length=\(fmt((x * x + y * y).squareRoot())))"
  }

  static func +(lhs: Vector, rhs: Vector) -> Vector {
    return Vector(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
  }

  static func -(lhs: Vector, rhs: Vector) -> Vector {
    return Vector(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
  }

  static func *(lhs: Vector, scalar: T) -> Vector {
    return Vector(x: lhs.x * scalar, y: lhs.y * scalar)
  }

  static func /(lhs: Vector, scalar: T) -> Vector where T: FloatingPoint {
    return Vector(x: lhs.x / scalar, y: lhs.y / scalar)
  }
}

// the vector of the given slope and length, as main_py.py builds it
extension Vector where T == Double {
  static func fromSlope(slope: Double, length: Double) -> Vector {
    let angle = atan(slope)
    return Vector(x: length * sin(angle), y: length * cos(angle))
  }
}

let v1 = Vector.fromSlope(slope: 1, length: 1)

print("Pretty print:")
print(v1.prettyPrinted())
print()
print("Addition:")
let v2 = v1 + v1
print(v2.prettyPrinted())
print()
print("Subtraction:")
print((v2 - v1).prettyPrinted())
print()
print("Multiplication:")
print((v1 * 2).prettyPrinted())
print()
print("Division:")
print((v2 / 2).prettyPrinted())
