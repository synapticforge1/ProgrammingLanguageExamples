// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func f(_ x: Double) -> Double {
    return x * x * x - 3.0 * x * x + 2.0 * x
}

let step = 1.0e-3
var x = -1.0
var s = f(x) > 0.0

while x <= 3.0 {
    let value = f(x)
    if value == 0.0 {
        print("Root found at \(String(format: "%e", x))")
    } else if (value > 0.0) != s {
        print("Root found near \(String(format: "%e", x))")
    }
    s = value > 0.0
    x += step
}
