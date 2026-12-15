// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let rawText = try! String(contentsOfFile: "rsc/Traceback.txt", encoding: .utf8)
    .replacingOccurrences(of: "\r\n", with: "\n")
for p in rawText.components(separatedBy: "\n\n") {
    if p.contains("SystemError") {
        if let range = p.range(of: "Traceback (most recent call last):") {
            print(String(p[range.lowerBound...]))
            print("----------------")
        }
    }
}
