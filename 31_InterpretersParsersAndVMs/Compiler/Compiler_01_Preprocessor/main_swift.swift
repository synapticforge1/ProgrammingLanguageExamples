// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import Foundation

let maxIncludeDepth = 5
var constants: [String: String] = [:]
var macros: [String: (params: [String], expr: String)] = [:]
var out = ""

func isWord(_ c: UInt8) -> Bool {
    return (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 95
}
func isIdentStart(_ c: UInt8) -> Bool {
    return (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || c == 95
}
func isParamChar(_ c: UInt8) -> Bool {
    return isWord(c) || c == 46 || c == 44 || c == 32 || c == 9
}

func str(_ b: ArraySlice<UInt8>) -> String {
    return String(decoding: b, as: UTF8.self)
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
    exit(1)
}

// #include "file" -> file name, or nil
func matchInclude(_ line: [UInt8]) -> String? {
    let kw = Array("#include".utf8)
    if line.count < kw.count || Array(line[0..<kw.count]) != kw { return nil }
    var i = 8
    if i >= line.count || (line[i] != 32 && line[i] != 9) { return nil }
    while i < line.count && (line[i] == 32 || line[i] == 9) { i += 1 }
    if i >= line.count || line[i] != 34 { return nil }
    i += 1
    let b = i
    if i >= line.count || !isIdentStart(line[i]) { return nil }
    while i < line.count && (isWord(line[i]) || line[i] == 46 || line[i] == 47) { i += 1 }
    if i >= line.count || line[i] != 34 { return nil }
    let name = str(line[b..<i])
    i += 1
    while i < line.count && (line[i] == 32 || line[i] == 9) { i += 1 }
    return i == line.count ? name : nil
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> (name, params or nil, expr), or nil
func matchDefine(_ line: [UInt8]) -> (String, String?, String)? {
    let kw = Array("#define".utf8)
    if line.count < kw.count || Array(line[0..<kw.count]) != kw { return nil }
    var i = 7
    let n = line.count
    if i >= n || (line[i] != 32 && line[i] != 9) { return nil }
    while i < n && (line[i] == 32 || line[i] == 9) { i += 1 }
    if i >= n || !isIdentStart(line[i]) { return nil }
    let b = i
    while i < n && isWord(line[i]) { i += 1 }
    let name = str(line[b..<i])
    var params: String? = nil
    if i < n && line[i] == 40 {
        i += 1
        let pb = i
        while i < n && isParamChar(line[i]) { i += 1 }
        if i >= n || line[i] != 41 { return nil }
        params = str(line[pb..<i])
        i += 1
    }
    if i >= n || line[i] != 32 { return nil }
    while i < n && line[i] == 32 { i += 1 }
    return (name, params, str(line[i...]))
}

func parseParameters(_ params: String) -> [String] {
    return params.split(separator: ",", omittingEmptySubsequences: false).map {
        $0.trimmingCharacters(in: .whitespaces)
    }
}

// Replaces whole words by f(word), or keeps the word when f gives nil.
func mapWords(_ text: String, _ f: (String) -> String?) -> String {
    let b = Array(text.utf8)
    var res: [UInt8] = []
    var i = 0
    while i < b.count {
        if isWord(b[i]) {
            var j = i
            while j < b.count && isWord(b[j]) { j += 1 }
            let w = str(b[i..<j])
            if let r = f(w) { res.append(contentsOf: Array(r.utf8)) } else { res.append(contentsOf: b[i..<j]) }
            i = j
        } else {
            res.append(b[i])
            i += 1
        }
    }
    return String(decoding: res, as: UTF8.self)
}

func expandCall(_ name: String, _ paramText: String, _ original: String) -> String {
    let args = parseParameters(paramText)
    guard let m = macros[name], m.params.count == args.count else { return original }
    let body = mapWords(m.expr) { w in
        if let k = m.params.lastIndex(of: w) { return args[k] }
        return nil
    }
    return mapWords(body) { w in constants[w] }
}

func expandLiteral(_ line: [UInt8]) -> String {
    var res: [UInt8] = []
    let n = line.count
    var i = 0
    while i < n {
        if line[i] == 35 {
            var j = i + 1
            if j < n && isIdentStart(line[j]) {
                while j < n && isWord(line[j]) { j += 1 }
                let name = str(line[(i + 1)..<j])
                if j < n && line[j] == 40 {
                    j += 1
                    let b = j
                    while j < n && isParamChar(line[j]) { j += 1 }
                    if j + 1 < n && line[j] == 41 && line[j + 1] == 35 {
                        res.append(contentsOf: Array(expandCall(name, str(line[b..<j]), str(line[i..<(j + 2)])).utf8))
                        i = j + 2
                        continue
                    }
                }
            }
            res.append(35)
            i += 1
        } else {
            res.append(line[i])
            i += 1
        }
    }
    return String(decoding: res, as: UTF8.self)
}

func readFile(_ name: String) -> [UInt8] {
    guard let data = FileManager.default.contents(atPath: name) else { fail("cannot read " + name) }
    return [UInt8](data)
}

func preprocess(_ source: [UInt8], _ depth: Int) {
    var lines = source.split(separator: 10, omittingEmptySubsequences: false).map { Array($0) }
    let endsWithNewline = source.last == 10
    if let last = lines.last, last.isEmpty { lines.removeLast() }
    for (n, line) in lines.enumerated() {
        if let inc = matchInclude(line) {
            if depth + 1 > maxIncludeDepth { fail("maximum include depth reached") }
            preprocess(readFile(inc), depth + 1)
            continue
        }
        if let (name, params, expr) = matchDefine(line) {
            if let p = params {
                if macros[name] != nil { fail("illegal macro redefinition '\(name)'") }
                macros[name] = (parseParameters(p), expr)
            } else {
                if constants[name] != nil { fail("illegal constant redefinition '\(name)'") }
                constants[name] = expr
            }
            continue
        }
        out += expandLiteral(line)
        if n < lines.count - 1 || endsWithNewline { out += "\n" }
    }
}

let infile = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
preprocess(readFile(infile), 0)
FileHandle.standardOutput.write(out.data(using: .utf8)!)
