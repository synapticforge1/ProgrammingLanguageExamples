// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads argv[1] or rsc/input.txt.
import Foundation

let infile = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
let input = try! String(contentsOfFile: infile, encoding: .utf8)
let ns = input as NSString
let re = try! NSRegularExpression(pattern: "(\\s)include\\(\"([^\"]+)\"\\)(\\s)")
var output = ""
var last = 0
for m in re.matches(in: input, range: NSRange(location: 0, length: ns.length)) {
    output += ns.substring(with: NSRange(location: last, length: m.range.location - last))
    let name = ns.substring(with: m.range(at: 2))
    if let content = try? String(contentsOfFile: name, encoding: .utf8) {
        output += ns.substring(with: m.range(at: 1)) + content + ns.substring(with: m.range(at: 3))
    } else {
        FileHandle.standardError.write("Warning: unable to open \(name)\n".data(using: .utf8)!)
        output += ns.substring(with: m.range)
    }
    last = m.range.location + m.range.length
}
output += ns.substring(from: last)
print(output, terminator: "")
