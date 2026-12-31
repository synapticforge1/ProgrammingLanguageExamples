// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; a thrown error replaces C's longjmp.
import Foundation

struct Failed: Error {}

var src: [UInt8] = [] // the statement being checked
var pos = 0           // current position in it

func ch(_ i: Int) -> UInt8 { i < src.count ? src[i] : 0 }
func isSpace(_ c: UInt8) -> Bool { c == 32 || (c >= 9 && c <= 13) }
func isDigit(_ c: UInt8) -> Bool { c >= 48 && c <= 57 }
func isAlpha(_ c: UInt8) -> Bool { (c >= 97 && c <= 122) || (c >= 65 && c <= 90) }
func isAlnum(_ c: UInt8) -> Bool { isDigit(c) || isAlpha(c) }

func at(_ c: Character) -> Bool {
    if ch(pos) == c.asciiValue! { pos += 1; return true }
    return false
}

func test(_ s: String) -> Bool {
    let b = Array(s.utf8)
    if pos + b.count > src.count { return false }
    for k in 0..<b.count where src[pos + k] != b[k] { return false }
    return !isAlnum(ch(pos + b.count)) && ch(pos + b.count) != 95
}

func isWord(_ s: String) -> Bool {
    if test(s) { pos += s.utf8.count; return true }
    return false
}

func error(_ message: String) throws {
    print("false  " + String(decoding: src, as: UTF8.self) + "\n" + String(repeating: " ", count: pos + 7) + "^ " + message)
    throw Failed()
}

func skipSpace() { while isSpace(ch(pos)) { pos += 1 } }

func expr(_ level: Int) throws {
    skipSpace()
    if at("(") {
        try expr(0)
        if !at(")") { try error("missing close paren") }
    } else if level <= 4 && isWord("not") {
        try expr(6)
    } else if test("or") || test("and") || test("not") {
        try error("expected a primary, found an operator")
    } else if isDigit(ch(pos)) {
        while isDigit(ch(pos)) { pos += 1 }
    } else if isAlpha(ch(pos)) {
        while isAlnum(ch(pos)) || ch(pos) == 95 { pos += 1 }
    } else {
        try error("expected a primary")
    }

    while true { // then look for zero or more valid following operators
        skipSpace()
        if level <= 2 && isWord("or") { try expr(3) }
        else if level <= 3 && isWord("and") { try expr(4) }
        else if level <= 4 && (at("=") || at("<")) { try expr(5) }
        else if level == 5 && (ch(pos) == 61 || ch(pos) == 60) { try error("non-associative") }
        else if level <= 6 && (at("+") || at("-")) { try expr(7) }
        else if level <= 7 && (at("*") || at("/")) { try expr(8) }
        else { break }
    }
}

func parse(_ source: String) {
    src = Array(source.utf8)
    pos = 0
    do {
        try expr(0)
        if pos < src.count { try error("unexpected character following valid parse") }
        print(" true  " + source)
    } catch {
    }
}

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)
for raw in text.split(separator: "\n", omittingEmptySubsequences: true) {
    var line = String(raw)
    if line.hasSuffix("\r") { line.removeLast() }
    if !line.isEmpty { parse(line) }
}
