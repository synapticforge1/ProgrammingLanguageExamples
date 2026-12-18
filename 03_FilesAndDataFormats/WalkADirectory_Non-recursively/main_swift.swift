// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let names = try FileManager.default.contentsOfDirectory(atPath: "rsc")
// sort by UTF-8 bytes (ordinal order)
for n in names.sorted(by: { Array($0.utf8).lexicographicallyPrecedes(Array($1.utf8)) }) {
    if n.hasSuffix(".mp3") {
        print(n)
    }
}
