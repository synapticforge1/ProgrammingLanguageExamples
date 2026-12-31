// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each value is printed with String(format: "%.14g") (D74): 14 significant digits.
import Foundation

func g14(_ x: Double) -> String {
  return String(format: "%.14g", x)
}

let pi = 4 * atan(1.0)
// Pi / 4 is 45 degrees. All answers should be the same.
let radians = pi / 4
let degrees = 45.0
print("Sine: \(g14(sin(radians))) \(g14(sin(degrees * pi / 180)))")
print("Cosine: \(g14(cos(radians))) \(g14(cos(degrees * pi / 180)))")
print("Tangent: \(g14(tan(radians))) \(g14(tan(degrees * pi / 180)))")
var temp = asin(sin(radians))
print("Arcsine: \(g14(temp)) \(g14(temp * 180 / pi))")
temp = acos(cos(radians))
print("Arccosine: \(g14(temp)) \(g14(temp * 180 / pi))")
temp = atan(tan(radians))
print("Arctangent: \(g14(temp)) \(g14(temp * 180 / pi))")
