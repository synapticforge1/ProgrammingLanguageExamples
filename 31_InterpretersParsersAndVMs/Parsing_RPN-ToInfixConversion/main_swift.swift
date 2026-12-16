// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Entry {
    var prec: Int
    var expr: String
    var rep: String
}

let nPrec = 9

// precedence, right associative
let opa: [String: (prec: Int, rAssoc: Bool)] = [
    "^": (4, true),
    "*": (3, false),
    "/": (3, false),
    "+": (2, false),
    "-": (2, false),
]

func parseRPN(_ e: String) -> String {
    var stack: [Entry] = []
    print("TOKEN  STACK")
    for tok in e.split(separator: " ").map(String.init) {
        if let op = opa[tok] {
            let rhs = stack.removeLast()
            var lhs = stack.removeLast()
            if lhs.prec < op.prec || (lhs.prec == op.prec && op.rAssoc) {
                lhs.expr = "(\(lhs.expr))"
            }
            lhs.rep = "Node(\(rhs.rep),'\(tok)',\(lhs.rep))"
            lhs.expr += " \(tok) "
            if rhs.prec < op.prec || (rhs.prec == op.prec && !op.rAssoc) {
                lhs.expr += "(\(rhs.expr))"
            } else {
                lhs.expr += rhs.expr
            }
            lhs.prec = op.prec
            stack.append(lhs)
        } else {
            stack.append(Entry(prec: nPrec, expr: tok, rep: "'\(tok)'"))
        }
        print(tok + String(repeating: " ", count: max(0, 7 - tok.count)) + "[" + stack.map { $0.rep }.joined(separator: ", ") + "]")
    }
    return stack[0].expr
}

let tests = ["3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"]
for (i, t) in tests.enumerated() {
    if i > 0 { print("") }
    let result = parseRPN(t)
    print("Input:  \(t)")
    print("Output: \(result)")
}
