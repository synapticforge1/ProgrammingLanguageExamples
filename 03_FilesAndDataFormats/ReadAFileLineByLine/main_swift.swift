// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let text = try! String(contentsOfFile: "rsc/input.txt", encoding: .utf8)
text.enumerateLines { line, _ in
    print(line.trimmingCharacters(in: .whitespacesAndNewlines))
}
