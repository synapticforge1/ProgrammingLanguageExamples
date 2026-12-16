// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Swift solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
struct Evaluator {
    let s: [UInt8]
    let a: Int
    let b: Int
    var pos = 0

    init(_ src: String, a: Int, b: Int) {
        self.s = Array(src.utf8)
        self.a = a
        self.b = b
    }

    mutating func peek() -> UInt8 {
        while pos < s.count && s[pos] == 32 { pos += 1 }
        return pos < s.count ? s[pos] : 0
    }

    mutating func unary() -> Int {
        let c = peek()
        if c == 45 {
            pos += 1
            return -unary()
        }
        if c >= 48 && c <= 57 {
            var n = 0
            while pos < s.count && s[pos] >= 48 && s[pos] <= 57 {
                n = n * 10 + Int(s[pos] - 48)
                pos += 1
            }
            return n
        }
        if c >= 97 && c <= 122 {
            let start = pos
            while pos < s.count && s[pos] >= 97 && s[pos] <= 122 { pos += 1 }
            let name = String(decoding: s[start..<pos], as: UTF8.self)
            if name == "abs" {
                precondition(peek() == 40, "expected (")
                pos += 1
                let v = expr()
                precondition(peek() == 41, "expected )")
                pos += 1
                return abs(v)
            }
            if name == "a" { return a }
            if name == "b" { return b }
            fatalError("unknown name \(name)")
        }
        fatalError("unexpected character")
    }

    mutating func expr() -> Int {
        var v = unary()
        while peek() == 42 {
            pos += 1
            v *= unary()
        }
        return v
    }

    mutating func run() -> Int {
        let v = expr()
        precondition(peek() == 0, "trailing input")
        return v
    }
}

let a = -5, b = 7
var evaluator = Evaluator("abs(a * b)", a: a, b: b)
print(evaluator.run())
