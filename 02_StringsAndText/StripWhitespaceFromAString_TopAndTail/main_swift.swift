// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func show(_ s: String) {
    let e = s.replacingOccurrences(of: "\t", with: "\\t")
        .replacingOccurrences(of: "\r", with: "\\r")
        .replacingOccurrences(of: "\n", with: "\\n")
    print("'\(e)'")
}

func isWS(_ c: UnicodeScalar) -> Bool {
    return c == " " || c == "\t" || c == "\n" || c == "\r" || c == "\u{0B}" || c == "\u{0C}"
}

func lstrip(_ s: String) -> String {
    let u = Array(s.unicodeScalars)
    var i = 0
    while i < u.count && isWS(u[i]) { i += 1 }
    var r = String.UnicodeScalarView()
    r.append(contentsOf: u[i...])
    return String(r)
}

func rstrip(_ s: String) -> String {
    let u = Array(s.unicodeScalars)
    var n = u.count
    while n > 0 && isWS(u[n - 1]) { n -= 1 }
    var r = String.UnicodeScalarView()
    r.append(contentsOf: u[0..<n])
    return String(r)
}

let s = " \t \r \n String with spaces  \t  \r  \n  "
show(s)
show(lstrip(s))
show(rstrip(s))
show(lstrip(rstrip(s)))
