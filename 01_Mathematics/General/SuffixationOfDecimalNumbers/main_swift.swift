// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let suffixes = ["", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"]

func suffize(_ input: String, _ digits: Int? = nil, _ base: Int = 10) -> String {
    let exponentDistance = base == 2 ? 10 : 3
    var num = input.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "")
    var numSign = ""
    if num.hasPrefix("+") || num.hasPrefix("-") {
        numSign = String(num.removeFirst())
    }
    var value = abs(Double(num)!)

    var suffixIndex = 0
    if base == 10 && value >= 1e100 {
        suffixIndex = 13
        value /= 1e100
    } else if value > 1 {
        let magnitude = floor(log(value) / log(Double(base)))
        suffixIndex = min(Int(floor(magnitude / Double(exponentDistance))), 12)
        value /= pow(Double(base), Double(exponentDistance * suffixIndex))
    }

    var numStr: String
    if let d = digits {
        numStr = String(format: "%.\(d)f", value)
    } else {
        numStr = String(format: "%.3f", value)
        while numStr.hasSuffix("0") { numStr.removeLast() }
        while numStr.hasSuffix(".") { numStr.removeLast() }
    }
    return numSign + numStr + suffixes[suffixIndex] + (base == 2 ? "i" : "")
}

let tests: [(String, Int?, Int?)] = [
    ("87,654,321", nil, nil),
    ("-998,877,665,544,332,211,000", 3, nil),
    ("+112,233", 0, nil),
    ("16,777,216", 1, nil),
    ("456,789,100,000,000", 2, nil),
    ("456,789,100,000,000", 2, 10),
    ("456,789,100,000,000", 5, 2),
    ("456,789,100,000.000e+00", 0, 10),
    ("+16777216", nil, 2),
    ("1.2e101", nil, nil),
]
for (num, digits, base) in tests {
    var label = num
    if digits != nil || base != nil { label += " " + (digits.map { String($0) } ?? "None") }
    if let b = base { label += " \(b)" }
    print("\(label) : \(suffize(num, digits, base ?? 10))")
}
