// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let allSyms = [
    "End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
    "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
    "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
    "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
    "Integer", "String",
]
let tkEOI = 0, tkMul = 1, tkDiv = 2, tkMod = 3, tkAdd = 4, tkSub = 5, tkNot = 7,
    tkLss = 8, tkLeq = 9, tkGtr = 10, tkGeq = 11, tkEq = 12, tkNeq = 13, tkAssign = 14,
    tkAnd = 15, tkOr = 16, tkIf = 17, tkElse = 18, tkWhile = 19, tkPrint = 20, tkPutc = 21,
    tkLparen = 22, tkRparen = 23, tkLbrace = 24, tkRbrace = 25, tkSemi = 26, tkComma = 27,
    tkIdent = 28, tkInteger = 29, tkString = 30

// single character only symbols
let symbols: [UInt8: Int] = [
    UInt8(ascii: "{"): tkLbrace, UInt8(ascii: "}"): tkRbrace, UInt8(ascii: "("): tkLparen,
    UInt8(ascii: ")"): tkRparen, UInt8(ascii: "+"): tkAdd, UInt8(ascii: "-"): tkSub,
    UInt8(ascii: "*"): tkMul, UInt8(ascii: "%"): tkMod, UInt8(ascii: ";"): tkSemi,
    UInt8(ascii: ","): tkComma,
]
let keyWords = ["if": tkIf, "else": tkElse, "print": tkPrint, "putc": tkPutc, "while": tkWhile]

var src: [UInt8] = []
var pos = 0
var theCh = 32 // dummy first char - but it must be a space; -1 means end of input
var theCol = 0
var theLine = 1

struct Tok {
    var tok: Int
    var line: Int
    var col: Int
    var n: Int = 0
    var text: String = ""
}

func ch(_ c: Character) -> Int { return Int(c.asciiValue!) }

// show error and exit
func error(_ line: Int, _ col: Int, _ msg: String) -> Never {
    print("\(line) \(col) \(msg)")
    exit(1)
}

// get the next character from the input
@discardableResult
func nextCh() -> Int {
    if pos < src.count {
        theCh = Int(src[pos])
        pos += 1
    } else {
        theCh = -1
    }
    theCol += 1
    if theCh == 10 {
        theLine += 1
        theCol = 0
    }
    return theCh
}

func isDigit(_ c: Int) -> Bool { return c >= 48 && c <= 57 }
func isAlnum(_ c: Int) -> Bool { return isDigit(c) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) }
func isSpace(_ c: Int) -> Bool { return c == 32 || (c >= 9 && c <= 13) }

// 'x' - character constants
func charLit(_ errLine: Int, _ errCol: Int) -> Tok {
    nextCh() // skip opening quote
    var n = theCh
    if theCh == ch("'") {
        error(errLine, errCol, "empty character constant")
    } else if theCh == ch("\\") {
        nextCh()
        if theCh == ch("n") {
            n = 10
        } else if theCh == ch("\\") {
            n = 92
        } else {
            error(errLine, errCol, "unknown escape sequence \\\(theCh)")
        }
    }
    if nextCh() != ch("'") {
        error(errLine, errCol, "multi-character constant")
    }
    nextCh()
    return Tok(tok: tkInteger, line: errLine, col: errCol, n: n)
}

// "string" (the text keeps its escapes, as the task output shows them)
func stringLit(_ start: Int, _ errLine: Int, _ errCol: Int) -> Tok {
    var text: [UInt8] = []
    while nextCh() != start {
        if theCh == -1 { error(errLine, errCol, "EOF while scanning string literal") }
        if theCh == 10 { error(errLine, errCol, "EOL while scanning string literal") }
        if theCh == ch("\\") {
            nextCh()
            if theCh != ch("n") && theCh != ch("\\") {
                error(errLine, errCol, "escape sequence unknown \\\(theCh)")
            }
            text.append(UInt8(ascii: "\\"))
        }
        text.append(UInt8(theCh))
    }
    nextCh()
    return Tok(tok: tkString, line: errLine, col: errCol, text: String(decoding: text, as: UTF8.self))
}

// handle identifiers and integers
func identOrInt(_ errLine: Int, _ errCol: Int) -> Tok {
    var isNumber = true
    var text = ""
    while isAlnum(theCh) || theCh == ch("_") {
        text.append(Character(UnicodeScalar(UInt8(theCh))))
        if !isDigit(theCh) { isNumber = false }
        nextCh()
    }
    if text.isEmpty {
        error(errLine, errCol, "ident_or_int: unrecognized character: (\(theCh))")
    }
    if isDigit(Int(text.utf8.first!)) {
        if !isNumber { error(errLine, errCol, "invalid number: \(text)") }
        return Tok(tok: tkInteger, line: errLine, col: errCol, n: Int(text)!)
    }
    if let k = keyWords[text] { return Tok(tok: k, line: errLine, col: errCol) }
    return Tok(tok: tkIdent, line: errLine, col: errCol, text: text)
}

// look ahead for '>=', etc.
func follow(_ expect: Character, _ ifyes: Int, _ ifno: Int, _ errLine: Int, _ errCol: Int) -> Tok {
    if nextCh() == ch(expect) {
        nextCh()
        return Tok(tok: ifyes, line: errLine, col: errCol)
    }
    if ifno == tkEOI {
        error(errLine, errCol, "follow: unrecognized character: (\(theCh))")
    }
    return Tok(tok: ifno, line: errLine, col: errCol)
}

// return the next token
func gettok() -> Tok {
    while true {
        while isSpace(theCh) { nextCh() }
        let errLine = theLine
        let errCol = theCol
        if theCh == -1 { return Tok(tok: tkEOI, line: errLine, col: errCol) }
        if theCh == ch("/") {
            if nextCh() != ch("*") { return Tok(tok: tkDiv, line: errLine, col: errCol) }
            // comment found
            nextCh()
            var closed = false
            while !closed {
                if theCh == ch("*") {
                    if nextCh() == ch("/") {
                        nextCh()
                        closed = true
                    }
                } else if theCh == -1 {
                    error(errLine, errCol, "EOF in comment")
                } else {
                    nextCh()
                }
            }
            continue
        }
        if theCh == ch("'") { return charLit(errLine, errCol) }
        if theCh == ch("<") { return follow("=", tkLeq, tkLss, errLine, errCol) }
        if theCh == ch(">") { return follow("=", tkGeq, tkGtr, errLine, errCol) }
        if theCh == ch("=") { return follow("=", tkEq, tkAssign, errLine, errCol) }
        if theCh == ch("!") { return follow("=", tkNeq, tkNot, errLine, errCol) }
        if theCh == ch("&") { return follow("&", tkAnd, tkEOI, errLine, errCol) }
        if theCh == ch("|") { return follow("|", tkOr, tkEOI, errLine, errCol) }
        if theCh == ch("\"") { return stringLit(theCh, errLine, errCol) }
        if let sym = symbols[UInt8(theCh)] {
            nextCh()
            return Tok(tok: sym, line: errLine, col: errCol)
        }
        return identOrInt(errLine, errCol)
    }
}

func padLeft(_ s: String, _ w: Int) -> String {
    return String(repeating: " ", count: max(0, w - s.count)) + s
}
func padRight(_ s: String, _ w: Int) -> String {
    return s + String(repeating: " ", count: max(0, w - s.count))
}

let name = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
src = [UInt8](try! Data(contentsOf: URL(fileURLWithPath: name)))
while true {
    let t = gettok()
    var out = padLeft(String(t.line), 5) + "  " + padLeft(String(t.col), 5) + " " + padRight(allSyms[t.tok], 14)
    if t.tok == tkInteger {
        out += " \(t.n)"
    } else if t.tok == tkIdent {
        out += " \(t.text)"
    } else if t.tok == tkString {
        out += " \"\(t.text)\""
    }
    print(out)
    if t.tok == tkEOI { break }
}
