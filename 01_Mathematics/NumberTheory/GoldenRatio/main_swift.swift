// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

var oldPhi = 1.0
var phi = 1.0
var iters = 0
let limit = 1e-5
while true {
    phi = 1.0 + 1.0 / oldPhi
    iters += 1
    if abs(phi - oldPhi) <= limit { break }
    oldPhi = phi
}
// phi and the error with %.14g: 14 significant digits (D74), an exact tie going to the even digit
print("Final value of phi : " + String(format: "%.14g", phi))
let actualPhi = (1.0 + 5.0.squareRoot()) / 2.0
print("Number of iterations : \(iters)")
print("Error (approx) : " + String(format: "%.14g", phi - actualPhi))
