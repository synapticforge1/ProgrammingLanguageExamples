// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
import Foundation

let tkEOI = 0, tkMul = 1, tkDiv = 2, tkMod = 3, tkAdd = 4, tkSub = 5, tkNegate = 6, tkNot = 7, tkLss = 8,
    tkLeq = 9, tkGtr = 10, tkGeq = 11, tkEql = 12, tkNeq = 13, tkAssign = 14, tkAnd = 15, tkOr = 16, tkIf = 17,
    tkElse = 18, tkWhile = 19, tkPrint = 20, tkPutc = 21, tkLparen = 22, tkRparen = 23, tkLbrace = 24,
    tkRbrace = 25, tkSemi = 26, tkComma = 27, tkIdent = 28, tkInteger = 29, tkString = 30

let ndIdent = 0, ndString = 1, ndInteger = 2, ndSequence = 3, ndIf = 4, ndPrtc = 5, ndPrts = 6, ndPrti = 7,
    ndWhile = 8, ndAssign = 9, ndNegate = 10, ndNot = 11

let tokenNames = ["End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_negate",
    "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal", "Op_assign",
    "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String"]

let nodeNames = ["Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign",
    "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual",
    "Equal", "NotEqual", "And", "Or"]

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
let precedence = [-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1]
// node type made for each binary operator token
let binaryNode = [-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24]

func isBinary(_ t: Int) -> Bool { return precedence[t] >= 4 && precedence[t] <= 13 }

struct Token {
    var tok: Int
    var errLn: Int
    var errCol: Int
    var text: String
}

final class Tree {
    let nodeType: Int
    let left: Tree?
    let right: Tree?
    let value: String
    init(_ nodeType: Int, _ left: Tree?, _ right: Tree?, _ value: String) {
        self.nodeType = nodeType
        self.left = left
        self.right = right
        self.value = value
    }
}

var tokens: [Token] = []
var pos = 0
var token = Token(tok: tkEOI, errLn: 0, errCol: 0, text: "")

func reportError(_ line: Int, _ col: Int, _ msg: String) -> Never {
    FileHandle.standardError.write("(\(line), \(col)) error : \(msg)\n".data(using: .utf8)!)
    exit(1)
}

func loadTokens(_ text: String) {
    let ws: Set<Character> = [" ", "\t", "\r"]
    for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
        var rest = Substring(raw)
        while let l = rest.last, ws.contains(l) { rest.removeLast() }
        if rest.allSatisfy({ ws.contains($0) }) { continue }
        // {lineno} {colno} token optional, separated by runs of spaces
        var f: [String] = []
        for _ in 0..<3 {
            while let c = rest.first, ws.contains(c) { rest.removeFirst() }
            let word = rest.prefix(while: { !ws.contains($0) })
            f.append(String(word))
            rest = rest.dropFirst(word.count)
        }
        while let c = rest.first, ws.contains(c) { rest.removeFirst() }
        guard let tok = tokenNames.firstIndex(of: f[2]) else { reportError(0, 0, "Unknown token \(f[2])") }
        tokens.append(Token(tok: tok, errLn: Int(f[0]) ?? 0, errCol: Int(f[1]) ?? 0, text: String(rest)))
    }
}

func getTok() {
    if pos < tokens.count {
        token = tokens[pos]
        pos += 1
    } else {
        token = Token(tok: tkEOI, errLn: 0, errCol: 0, text: "")
    }
}

func makeNode(_ type: Int, _ left: Tree?, _ right: Tree? = nil) -> Tree { return Tree(type, left, right, "") }
func makeLeaf(_ type: Int, _ value: String) -> Tree { return Tree(type, nil, nil, value) }

func expect(_ msg: String, _ s: Int) {
    if token.tok == s {
        getTok()
        return
    }
    reportError(token.errLn, token.errCol, "\(msg): Expecting '\(tokenNames[s])', found '\(tokenNames[token.tok])'")
}

func expr(_ p: Int) -> Tree? {
    var x: Tree? = nil
    switch token.tok {
    case tkLparen:
        x = parenExpr()
    case tkSub, tkAdd:
        let op = token.tok
        getTok()
        let node = expr(precedence[tkNegate])
        x = op == tkSub ? makeNode(ndNegate, node) : node
    case tkNot:
        getTok()
        x = makeNode(ndNot, expr(precedence[tkNot]))
    case tkIdent:
        x = makeLeaf(ndIdent, token.text)
        getTok()
    case tkInteger:
        x = makeLeaf(ndInteger, token.text)
        getTok()
    default:
        reportError(token.errLn, token.errCol, "Expecting a primary, found: \(tokenNames[token.tok])")
    }
    while isBinary(token.tok) && precedence[token.tok] >= p {
        let op = token.tok
        getTok()
        let node = expr(precedence[op] + 1)
        x = makeNode(binaryNode[op], x, node)
    }
    return x
}

func parenExpr() -> Tree? {
    expect("parenExpr", tkLparen)
    let t = expr(0)
    expect("parenExpr", tkRparen)
    return t
}

func stmt() -> Tree? {
    var t: Tree? = nil
    switch token.tok {
    case tkIf:
        getTok()
        let e = parenExpr()
        let s = stmt()
        var s2: Tree? = nil
        if token.tok == tkElse {
            getTok()
            s2 = stmt()
        }
        t = makeNode(ndIf, e, makeNode(ndIf, s, s2))
    case tkPutc:
        getTok()
        let e = parenExpr()
        t = makeNode(ndPrtc, e)
        expect("Putc", tkSemi)
    case tkPrint:
        getTok()
        expect("Print", tkLparen)
        while true {
            var e: Tree
            if token.tok == tkString {
                e = makeNode(ndPrts, makeLeaf(ndString, token.text))
                getTok()
            } else {
                e = makeNode(ndPrti, expr(0))
            }
            t = makeNode(ndSequence, t, e)
            if token.tok != tkComma { break }
            getTok()
        }
        expect("Print", tkRparen)
        expect("Print", tkSemi)
    case tkSemi:
        getTok()
    case tkIdent:
        let v = makeLeaf(ndIdent, token.text)
        getTok()
        expect("assign", tkAssign)
        let e = expr(0)
        t = makeNode(ndAssign, v, e)
        expect("assign", tkSemi)
    case tkWhile:
        getTok()
        let e = parenExpr()
        let s = stmt()
        t = makeNode(ndWhile, e, s)
    case tkLbrace:
        getTok()
        while token.tok != tkRbrace && token.tok != tkEOI {
            t = makeNode(ndSequence, t, stmt())
        }
        expect("Lbrace", tkRbrace)
    case tkEOI:
        break
    default:
        reportError(token.errLn, token.errCol, "expecting start of statement, found '\(tokenNames[token.tok])'")
    }
    return t
}

func parse() -> Tree? {
    var t: Tree? = nil
    getTok()
    repeat {
        t = makeNode(ndSequence, t, stmt())
    } while token.tok != tkEOI
    return t
}

func prtAst(_ t: Tree?, _ out: inout String) {
    guard let t = t else {
        out += ";\n"
        return
    }
    let name = nodeNames[t.nodeType]
    if t.nodeType == ndIdent || t.nodeType == ndInteger || t.nodeType == ndString {
        out += name + String(repeating: " ", count: 14 - name.count) + t.value + "\n"
    } else {
        out += name + "\n"
        prtAst(t.left, &out)
        prtAst(t.right, &out)
    }
}

let args = CommandLine.arguments
let inName = args.count > 1 ? args[1] : "rsc/input.txt"
guard let text = try? String(contentsOfFile: inName, encoding: .utf8) else { reportError(0, 0, "Can't open \(inName)") }
loadTokens(text)
var output = ""
prtAst(parse(), &output)
FileHandle.standardOutput.write(output.data(using: .utf8)!)
