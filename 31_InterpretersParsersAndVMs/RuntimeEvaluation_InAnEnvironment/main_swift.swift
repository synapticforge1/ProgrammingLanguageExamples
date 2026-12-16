// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
struct Parser {
    let s: [UInt8]
    var pos = 0
    let env: [String: Int]

    init(_ code: String, _ env: [String: Int]) {
        self.s = Array(code.utf8)
        self.env = env
    }

    func isDigit(_ c: UInt8) -> Bool { return c >= 48 && c <= 57 }
    func isAlpha(_ c: UInt8) -> Bool { return (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95 }

    mutating func skip() {
        while pos < s.count && s[pos] == 32 { pos += 1 }
    }

    mutating func parseAtom() -> Int {
        skip()
        if pos < s.count && isDigit(s[pos]) {
            var v = 0
            while pos < s.count && isDigit(s[pos]) {
                v = v * 10 + Int(s[pos] - 48)
                pos += 1
            }
            return v
        }
        if pos < s.count && isAlpha(s[pos]) {
            let start = pos
            while pos < s.count && (isAlpha(s[pos]) || isDigit(s[pos])) { pos += 1 }
            let name = String(decoding: s[start..<pos], as: UTF8.self)
            guard let v = env[name] else { fatalError("unbound name") }
            return v
        }
        if pos < s.count && s[pos] == 40 {
            pos += 1
            let v = parsePower()
            skip()
            if pos >= s.count || s[pos] != 41 { fatalError("expected )") }
            pos += 1
            return v
        }
        fatalError("syntax error")
    }

    // power := atom [ "**" power ]   (right associative)
    mutating func parsePower() -> Int {
        let base = parseAtom()
        skip()
        if pos + 1 < s.count && s[pos] == 42 && s[pos + 1] == 42 {
            pos += 2
            let e = parsePower()
            var r = 1
            for _ in 0..<e { r *= base }
            return r
        }
        return base
    }
}

func evalIn(_ code: String, _ env: [String: Int]) -> Int {
    var p = Parser(code, env)
    let v = p.parsePower()
    p.skip()
    if p.pos != p.s.count { fatalError("trailing input") }
    return v
}

func evalWithX(_ code: String, _ a: Int, _ b: Int) -> Int {
    return evalIn(code, ["x": b]) - evalIn(code, ["x": a])
}

print(evalWithX("2 ** x", 3, 5))
