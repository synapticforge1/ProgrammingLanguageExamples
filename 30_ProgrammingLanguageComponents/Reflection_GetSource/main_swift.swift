// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no run-time reflection of source locations (D73), so the program reads its own source file,
// main_swift.swift, finds the definition of someFunc and prints its name, file, line and source text.
import Foundation

func someFunc() {
    print("someFunc called")
}

guard let text = try? String(contentsOfFile: "main_swift.swift", encoding: .utf8) else {
    print("cannot read the source file")
    exit(0)
}
var found = false
for (i, line) in text.components(separatedBy: "\n").enumerated() {
    if !found && line.hasPrefix("func someFunc(") {
        found = true
        print("Name of function : someFunc\nName of file     : main_swift.swift\nLine number      : \(i + 1)\nSource           :")
    }
    if found {
        print(line)
        if line.hasPrefix("}") { break }
    }
}
