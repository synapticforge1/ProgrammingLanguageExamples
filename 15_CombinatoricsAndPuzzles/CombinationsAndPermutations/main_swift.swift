// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_py.py (the Rosetta Code Swift solution needs the BigInt package, which is not available here). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func perm(_ n: Double, _ k: Double) -> Double {
    var result = 1.0
    var i = 0.0
    while i < k {
        result *= n - i
        i += 1.0
    }
    return result
}

func comb(_ n: Double, _ k: Double) -> Double {
    return perm(n, k) / perm(k, k)
}

let P = 12.0
let C = 60.0
var j = 1.0
var k = 10.0
while j < P {
    print("P(\(P),\(j)) = \(Int64(floor(perm(P, j))))")
    j += 1.0
}
while k < C {
    print("C(\(C),\(k)) = \(Int64(floor(comb(C, k))))")
    k += 10.0
}
