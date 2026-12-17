// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
import Foundation

var loc = ""
for name in ["LC_ALL", "LC_CTYPE", "LANG"] {
    if let v = ProcessInfo.processInfo.environment[name], !v.isEmpty {
        loc = v
        break
    }
}
if !loc.uppercased().contains("UTF") {
    FileHandle.standardError.write("Unicode support is not announced by the locale.\n".data(using: .utf8)!)
}
FileHandle.standardOutput.write("\u{25b3}\n".data(using: .utf8)!)
