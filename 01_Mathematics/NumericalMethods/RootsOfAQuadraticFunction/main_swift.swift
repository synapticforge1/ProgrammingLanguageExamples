// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// each number rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func num(_ x: Double) -> String {
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

struct Complex: CustomStringConvertible {
    let r: Double
    let i: Double

    var description: String {
        if i == 0.0 { return num(r) }
        if r == 0.0 { return "\(num(i))i" }
        return "\(num(r)) + \(num(i))i"
    }
}

enum Solution: CustomStringConvertible {
    case real(Double, Double)
    case complex(Complex, Complex)

    var description: String {
        switch self {
        case .real(let x1, let x2):
            return x1 == x2 ? "X1,2 = \(num(x1))" : "X1 = \(num(x1)), X2 = \(num(x2))"
        case .complex(let x1, let x2):
            return "X1 = \(x1), X2 = \(x2)"
        }
    }
}

struct Equation: CustomStringConvertible {
    let a: Double
    let b: Double
    let c: Double

    init(_ a: Double, _ b: Double, _ c: Double) {
        self.a = a
        self.b = b
        self.c = c
    }

    var description: String { "Equation(\(num(a)), \(num(b)), \(num(c)))" }

    var quadraticRoots: Solution {
        let a2 = a + a
        let d = b * b - 4.0 * a * c  // discriminant
        if d < 0.0 {
            let r = -b / a2
            let i = (-d).squareRoot() / a2
            return .complex(Complex(r: r, i: i), Complex(r: r, i: -i))
        }
        // avoid calculating -b +/- sqrt(d), to avoid any
        // subtractive cancellation when it is near zero.
        let r = b < 0.0 ? (-b + d.squareRoot()) / a2 : (-b - d.squareRoot()) / a2
        return .real(r, c / (a * r))
    }
}

let equations = [
    Equation(1.0, 22.0, -1323.0),  // two distinct real roots
    Equation(6.0, -23.0, 20.0),  // with a != 1.0
    Equation(1.0, -1.0e9, 1.0),  // with one root near zero
    Equation(1.0, 2.0, 1.0),  // one real root (double root)
    Equation(1.0, 0.0, 1.0),  // two imaginary roots
    Equation(1.0, 1.0, 1.0),  // two complex roots
]

for eq in equations {
    print("\(eq)\n\(eq.quadraticRoots)")
}
