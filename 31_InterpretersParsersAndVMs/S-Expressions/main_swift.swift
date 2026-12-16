// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no Swift solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

indirect enum Sexp {
    case list([Sexp])
    case str(String)
    case int(Int)
    case num(Double)
}

func isSpace(_ c: UInt8) -> Bool { c == 32 || (c >= 9 && c <= 13) }
func isDigit(_ c: UInt8) -> Bool { c >= 48 && c <= 57 }

// -?\d+(\.\d+)?
func isNumber(_ t: [UInt8]) -> Bool {
    var i = 0
    if i < t.count && t[i] == 45 { i += 1 }
    let d0 = i
    while i < t.count && isDigit(t[i]) { i += 1 }
    if i == d0 { return false }
    if i == t.count { return true }
    if t[i] != 46 { return false }
    i += 1
    let d1 = i
    while i < t.count && isDigit(t[i]) { i += 1 }
    return i > d1 && i == t.count
}

func parseSexp(_ text: String) -> Sexp {
    let s = Array(text.utf8)
    var stack: [[Sexp]] = []
    var out: [Sexp] = []
    var i = 0
    while i < s.count {
        let c = s[i]
        if isSpace(c) {
            i += 1
        } else if c == 40 { // (
            stack.append(out)
            out = []
            i += 1
        } else if c == 41 { // )
            precondition(!stack.isEmpty, "Trouble with nesting of brackets")
            let tmpout = out
            out = stack.removeLast()
            out.append(.list(tmpout))
            i += 1
        } else if c == 34, let close = s[(i + 1)...].firstIndex(of: 34) { // "quoted"
            out.append(.str(String(decoding: s[(i + 1)..<close], as: UTF8.self)))
            i = close + 1
        } else {
            var j = i
            while j < s.count && !isSpace(s[j]) && s[j] != 40 && s[j] != 41 { j += 1 }
            let tok = Array(s[i..<j])
            if isNumber(tok) {
                let v = Double(String(decoding: tok, as: UTF8.self))!
                out.append(v == v.rounded(.towardZero) ? .int(Int(v)) : .num(v))
            } else {
                out.append(.str(String(decoding: tok, as: UTF8.self)))
            }
            i = j
        }
    }
    precondition(stack.isEmpty, "Trouble with nesting of brackets")
    return out[0]
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
func reprSexp(_ e: Sexp) -> String {
    switch e {
    case .list(let xs): return "[" + xs.map(reprSexp).joined(separator: ", ") + "]"
    case .str(let s): return "'" + s + "'"
    case .int(let n): return String(n)
    case .num(let d): return String(d)
    }
}

func printSexp(_ e: Sexp) -> String {
    switch e {
    case .list(let xs): return "(" + xs.map(printSexp).joined(separator: " ") + ")"
    case .str(let s):
        let needsQuotes = s.utf8.contains { isSpace($0) || $0 == 40 || $0 == 41 }
        return needsQuotes ? "\"" + s + "\"" : s
    case .int(let n): return String(n)
    case .num(let d): return String(d)
    }
}

let sexp = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))"

print("Input S-expression: '" + sexp.replacingOccurrences(of: "\n", with: "\\n") + "'")
let parsed = parseSexp(sexp)
print("\nParsed to Python: " + reprSexp(parsed))
print("\nThen back to: '" + printSexp(parsed) + "'")
