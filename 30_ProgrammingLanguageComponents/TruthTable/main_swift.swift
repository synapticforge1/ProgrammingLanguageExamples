// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no eval for expression strings, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
import Foundation

struct Evaluator {
    let text: [Character]
    let env: [Character: Int]
    var pos = 0

    mutating func peek() -> Character? {
        while pos < text.count && text[pos] == " " { pos += 1 }
        return pos < text.count ? text[pos] : nil
    }

    mutating func parseOr() -> Int {
        var v = parseXor()
        while peek() == "|" { pos += 1; v |= parseXor() }
        return v
    }

    mutating func parseXor() -> Int {
        var v = parseAnd()
        while peek() == "^" { pos += 1; v ^= parseAnd() }
        return v
    }

    mutating func parseAnd() -> Int {
        var v = parseAtom()
        while peek() == "&" { pos += 1; v &= parseAtom() }
        return v
    }

    mutating func parseAtom() -> Int {
        let c = peek()!
        pos += 1
        if c == "(" {
            let v = parseOr()
            _ = peek()
            pos += 1 // the closing parenthesis
            return v
        }
        return env[c]!
    }
}

while true {
    print("\nBoolean expression: ", terminator: "")
    let bexp = (readLine() ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    if bexp.isEmpty { break }
    var names: [Character] = []
    for c in bexp where c.isLetter && !names.contains(c) { names.append(c) }
    print("\n" + names.map { String($0) }.joined(separator: " ") + " : " + bexp)
    for mask in 0..<(1 << names.count) {
        var env: [Character: Int] = [:]
        var values: [String] = []
        for (i, c) in names.enumerated() {
            let v = (mask >> (names.count - 1 - i)) & 1
            env[c] = v
            values.append(String(v))
        }
        var ev = Evaluator(text: Array(bexp), env: env)
        print(values.joined(separator: " ") + " : " + String(ev.parseOr()))
    }
}
print("\nThank you")
