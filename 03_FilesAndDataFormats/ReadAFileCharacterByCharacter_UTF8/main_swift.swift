// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

do {
  let text = try String(contentsOfFile: "rsc/input.txt", encoding: .utf8)
  for ch in text {
    print(ch)
  }
} catch {
  print("An error occurred: \(error.localizedDescription)")
}
