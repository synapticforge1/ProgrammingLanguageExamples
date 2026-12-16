// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no Swift solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Linux Foundation only. A Double's description is Python's float repr here (shortest text, ".0" on whole numbers).
import Foundation

var a: [Double] = []
let b: [String: (Double, Double) -> Double] = [
    "+": { x, y in y + x }, "-": { x, y in y - x }, "*": { x, y in y * x },
    "/": { x, y in y / x }, "^": { x, y in pow(y, x) },
]
for c in "3 4 2 * 1 5 - 2 3 ^ ^ / +".split(separator: " ").map(String.init) {
    if let f = b[c] {
        let x = a.removeLast()
        let y = a.removeLast()
        a.append(f(x, y))
    } else {
        a.append(Double(c)!)
    }
    print("\(c) \(a)")
}
