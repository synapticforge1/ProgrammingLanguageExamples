// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no Swift solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

indirect enum Node {
    case leaf(Double)
    case bin(Character, Node, Node)

    func eval() -> Double {
        switch self {
        case .leaf(let v):
            return v
        case .bin(let op, let l, let r):
            let a = l.eval(), b = r.eval()
            switch op {
            case "+": return a + b
            case "-": return a - b
            case "*": return a * b
            default: return a / b
            }
        }
    }
}

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
func stackPrec(_ op: Character) -> Int { op == "(" ? 0 : (op == "+" || op == "-") ? 2 : 3 }
// precedence an arriving operator reduces against (index 2 of main_py's tuple)
func arrivePrec(_ op: Character) -> Int { op == "(" ? 8 : (op == "+" || op == "-") ? 2 : 3 }

class Yaccer {
    var operstak: [Character] = []
    var nodestak: [Node] = []
    var expectValue = true // state1 (a value or open paren) versus state2 (an operator or close paren)

    func v(_ valStrg: String) {
        if !expectValue { syntaxErr(valStrg); return }
        nodestak.append(.leaf(Double(valStrg)!))
        expectValue = false
    }

    func o(_ operchar: Character) {
        if expectValue { syntaxErr(String(operchar)); return }
        redeuce(arrivePrec(operchar))
        operstak.append(operchar)
        expectValue = true
    }

    func po(_ operchar: Character) {
        if !expectValue { syntaxErr(String(operchar)); return }
        redeuce(arrivePrec(operchar))
        operstak.append(operchar)
        expectValue = true
    }

    func syntaxErr(_ char: String) {
        print("parse error - near operator \"\(char)\"")
    }

    func pc(_ operchar: Character) {
        if expectValue { syntaxErr(String(operchar)); return }
        redeuce(1)
        if operstak.count > 0 {
            operstak.removeLast() // pop off open parenthesis
        } else {
            print("Error - no open parenthesis matches close parens.")
        }
        expectValue = false
    }

    func end() -> Node {
        redeuce(0)
        return nodestak.removeLast()
    }

    func redeuce(_ precidence: Int) {
        while operstak.count > 0 {
            let tailOper = operstak[operstak.count - 1]
            if stackPrec(tailOper) < precidence { break }
            operstak.removeLast()
            let vrgt = nodestak.removeLast()
            let vlft = nodestak.removeLast()
            nodestak.append(.bin(tailOper, vlft, vrgt))
        }
    }
}

func lex(_ exprssn: String, _ p: Yaccer) -> Node {
    let chars = Array(exprssn)
    var bgn = -1
    var cp = -1
    for c in chars {
        cp += 1
        if "+-/*()".contains(c) {
            if bgn >= 0 {
                p.v(String(chars[bgn..<cp]))
                bgn = -1
            }
            if c == "(" { p.po(c) }
            else if c == ")" { p.pc(c) }
            else { p.o(c) }
        } else if c == " " || c == "\t" {
            if bgn >= 0 {
                p.v(String(chars[bgn..<cp]))
                bgn = -1
            }
        } else if "0123456789".contains(c) {
            if bgn < 0 { bgn = cp }
        } else {
            print("Invalid character in expression")
            if bgn >= 0 {
                p.v(String(chars[bgn..<cp]))
                bgn = -1
            }
        }
    }
    if bgn >= 0 {
        p.v(String(chars[bgn..<(cp + 1)]))
        bgn = -1
    }
    return p.end()
}

func fmt(_ x: Double) -> String {
    x == x.rounded(.down) ? String(Int64(x)) : "\(x)"
}

let expr = "(1+3)*7"
let astTree = lex(expr, Yaccer())
print("\(expr) = \(fmt(astTree.eval()))")
