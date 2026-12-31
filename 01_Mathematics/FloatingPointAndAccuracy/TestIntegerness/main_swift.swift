// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of Doubles, as Swift has no complex type.
import Foundation

func isint(_ re: Double, _ im: Double = 0) -> Bool {
    return im == 0 && re.isFinite && re == re.rounded(.down)
}

func py(_ b: Bool) -> String {
    return b ? "True" : "False"
}

let list: [(Double, Double)] = [(1.0, 0), (2, 0), (3.0, 0.0), (4.1, 0), (3, 4), (5.6, 0)]
print("[" + list.map { py(isint($0.0, $0.1)) }.joined(separator: ", ") + "]")

print(py(isint(25.000000)))
print(py(isint(24.999999)))
print(py(isint(25.000100)))
print(py(isint(-2.1e120)))
print(py(isint(-5e-2)))
print(py(isint(Double.nan)))
print(py(isint(Double.infinity)))
print(py(isint(5.0, 0.0)))
print(py(isint(5, -5)))
