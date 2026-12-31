// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

func unityRoots(_ n: Int) -> [String] {
    var result: [String] = []
    for k in 1..<max(n, 1) {
        let a = Double(k * 2) * Double.pi / Double(n)
        var r = cos(a)
        var i = sin(a)
        if abs(r) < 1e-6 { r = 0.0 }
        if abs(i) < 1e-6 { i = 0.0 }
        if i == 0.0 {
            result.append(fmt(r))
        } else if r == 0.0 {
            result.append(fmt(i) + "i")
        } else {
            result.append(fmt(r) + " + " + fmt(i) + "i")
        }
    }
    return result
}

for n in 1...5 {
    print("[" + (["1"] + unityRoots(n)).joined(separator: ", ") + "]")
}
