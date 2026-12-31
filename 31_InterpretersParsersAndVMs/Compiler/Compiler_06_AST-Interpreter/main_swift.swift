// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let ndIdent = 0, ndString = 1, ndInteger = 2, ndSequence = 3, ndIf = 4, ndPrtc = 5, ndPrts = 6,
    ndPrti = 7, ndWhile = 8, ndAssign = 9, ndNegate = 10, ndNot = 11, ndMul = 12, ndDiv = 13,
    ndMod = 14, ndAdd = 15, ndSub = 16, ndLss = 17, ndLeq = 18, ndGtr = 19, ndGeq = 20,
    ndEql = 21, ndNeq = 22, ndAnd = 23, ndOr = 24

// Ordered like the node type numbers above
let names = [
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or",
]

final class Tree {
    let nodeType: Int
    let left: Tree?
    let right: Tree?
    let value: Int
    init(_ nodeType: Int, _ left: Tree?, _ right: Tree?, _ value: Int) {
        self.nodeType = nodeType
        self.left = left
        self.right = right
        self.value = value
    }
}

var stringPool: [String] = []
var globalNames: [String] = []
var globalValues: [Int] = []
var lines: [Substring] = []
var lineNo = 0
var out = ""

func flushOut() {
    FileHandle.standardOutput.write(out.data(using: .utf8)!)
    out = ""
}

func error(_ msg: String) -> Never {
    out += "error: \(msg)\n"
    flushOut()
    exit(1)
}

func b2i(_ b: Bool) -> Int { return b ? 1 : 0 }

func interp(_ x: Tree?) -> Int {          /* interpret the parse tree */
    guard let x = x else { return 0 }
    switch x.nodeType {
    case ndInteger: return x.value
    case ndIdent: return globalValues[x.value]
    case ndString: return x.value

    case ndAssign:
        let v = interp(x.right)
        globalValues[x.left!.value] = v
        return v
    case ndAdd: return interp(x.left) + interp(x.right)
    case ndSub: return interp(x.left) - interp(x.right)
    case ndMul: return interp(x.left) * interp(x.right)
    case ndDiv: return interp(x.left) / interp(x.right)
    case ndMod: return interp(x.left) % interp(x.right)
    case ndLss: return b2i(interp(x.left) < interp(x.right))
    case ndGtr: return b2i(interp(x.left) > interp(x.right))
    case ndLeq: return b2i(interp(x.left) <= interp(x.right))
    case ndGeq: return b2i(interp(x.left) >= interp(x.right))
    case ndEql: return b2i(interp(x.left) == interp(x.right))
    case ndNeq: return b2i(interp(x.left) != interp(x.right))
    case ndAnd: return b2i(interp(x.left) != 0 && interp(x.right) != 0)
    case ndOr: return b2i(interp(x.left) != 0 || interp(x.right) != 0)
    case ndNegate: return -interp(x.left)
    case ndNot: return b2i(interp(x.left) == 0)

    case ndIf:
        if interp(x.left) != 0 {
            _ = interp(x.right!.left)
        } else {
            _ = interp(x.right!.right)
        }
        return 0

    case ndWhile:
        while interp(x.left) != 0 {
            _ = interp(x.right)
        }
        return 0

    case ndPrtc:
        out += String(UnicodeScalar(UInt8(interp(x.left))))
        return 0
    case ndPrti:
        out += String(interp(x.left))
        return 0
    case ndPrts:
        out += stringPool[interp(x.left)]
        return 0

    case ndSequence:
        _ = interp(x.left)
        _ = interp(x.right)
        return 0

    default:
        error("interp: unknown tree type \(x.nodeType)")
    }
}

func getEnumValue(_ name: String) -> Int {
    guard let i = names.firstIndex(of: name) else { error("Unknown token \(name)") }
    return i
}

func fetchStringOffset(_ st: String) -> Int {
    let t = Array(st.utf8)
    var b: [UInt8] = []
    var i = 1
    while i < t.count - 1 {
        if t[i] == 0x5C && i + 2 < t.count && t[i + 1] == 0x6E {
            b.append(0x0A)
            i += 1
        } else if t[i] == 0x5C && i + 2 < t.count && t[i + 1] == 0x5C {
            b.append(0x5C)
            i += 1
        } else {
            b.append(t[i])
        }
        i += 1
    }
    let s = String(decoding: b, as: UTF8.self)
    if let idx = stringPool.firstIndex(of: s) { return idx }
    stringPool.append(s)
    return stringPool.count - 1
}

func fetchVarOffset(_ name: String) -> Int {
    if let idx = globalNames.firstIndex(of: name) { return idx }
    globalNames.append(name)
    globalValues.append(0)
    return globalNames.count - 1
}

func trimRight(_ s: Substring) -> String {
    var t = String(s)
    while let c = t.last, c == " " || c == "\t" || c == "\r" { t.removeLast() }
    return t
}

func loadAst() -> Tree? {
    if lineNo >= lines.count { return nil }
    let yytext = trimRight(lines[lineNo])
    lineNo += 1

    // get first token
    let tok = String(yytext.split(separator: " ", maxSplits: 1, omittingEmptySubsequences: false)[0])
    if tok.first == ";" { return nil }
    let nodeType = getEnumValue(tok)

    // if there is extra data, get it
    let p = String(yytext.dropFirst(tok.count)).trimmingCharacters(in: .whitespaces)
    if !p.isEmpty {
        var n = 0
        switch nodeType {
        case ndIdent: n = fetchVarOffset(p)
        case ndInteger: n = Int(p) ?? 0
        case ndString: n = fetchStringOffset(p)
        default: error("Unknown node type: \(p)")
        }
        return Tree(nodeType, nil, nil, n)
    }

    let left = loadAst()
    let right = loadAst()
    return Tree(nodeType, left, right, 0)
}

let fn = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
guard let data = FileManager.default.contents(atPath: fn) else { error("Can't open \(fn)") }
lines = String(decoding: data, as: UTF8.self).split(separator: "\n", omittingEmptySubsequences: false)
_ = interp(loadAst())
flushOut()
