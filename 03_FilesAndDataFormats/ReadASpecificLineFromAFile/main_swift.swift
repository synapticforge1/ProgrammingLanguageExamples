// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

if let text = try? String(contentsOfFile: "rsc/input.txt", encoding: .utf8) {
    // lines as Python's readlines() counts them: empty lines count, a final newline adds none
    var lines = text.components(separatedBy: "\n")
    if lines.last == "" { lines.removeLast() }
    if lines.count < 7 {
        print("There are only \(lines.count) lines in the file")
    } else {
        let line7 = lines[6].trimmingCharacters(in: .whitespacesAndNewlines)
        if line7.isEmpty {
            print("The seventh line is empty")
        } else {
            print("The seventh line is : \(line7)")
        }
    }
} else {
    print("File 'input.txt' not found.")
}
