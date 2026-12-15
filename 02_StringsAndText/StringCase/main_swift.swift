// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func swapcase(_ s: String) -> String {
    return String(s.map { $0.isUppercase ? Character($0.lowercased()) : Character($0.uppercased()) })
}

func capitalize(_ s: String) -> String {
    guard let f = s.first else { return s }
    return f.uppercased() + s.dropFirst().lowercased()
}

// like Python's str.title(): a letter after a non-letter starts a word
func title(_ s: String) -> String {
    var out = ""
    var prevAlpha = false
    for c in s {
        let a = c.isLetter
        out += a ? (prevAlpha ? c.lowercased() : c.uppercased()) : String(c)
        prevAlpha = a
    }
    return out
}

// like Python's string.capwords(): capitalize each space-separated word
func capwords(_ s: String) -> String {
    return s.split(separator: " ", omittingEmptySubsequences: false).map { capitalize(String($0)) }.joined(separator: " ")
}

print("alphaBETA".uppercased())
print("alphaBETA".lowercased())
print(swapcase("alphaBETA"))
print(capitalize("fOo bAR"))
print(title("fOo bAR"))
print(capwords("fOo bAR"))
print(title("foo's bar"))
print(capwords("foo's bar"))
