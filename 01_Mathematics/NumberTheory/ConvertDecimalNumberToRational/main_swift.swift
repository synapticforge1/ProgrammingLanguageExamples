// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Transliterated from main_ts.ts (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func toFraction(_ x: Double) -> String {
    if x < 0 {
        return "-" + toFraction(-x)
    }
    let tolerance = 0.0
    var h1 = 1.0
    var h2 = 0.0
    var k1 = 0.0
    var k2 = 1.0
    var b = x
    repeat {
        let a = floor(b)
        var aux = h1
        h1 = a * h1 + h2
        h2 = aux
        aux = k1
        k1 = a * k1 + k2
        k2 = aux
        b = 1 / (b - a)
    } while abs(x - h1 / k1) > x * tolerance

    return "\(Int(round(h1)))/\(Int(round(k1)))"
}

for d in [0.9054054, 0.518518, 0.75] {
    print("\(d) \(toFraction(d))")
}
for s in "0.9054054 0.518518 0.75".split(separator: " ") {
    print("\(s) \(toFraction(Double(s)!))")
}
