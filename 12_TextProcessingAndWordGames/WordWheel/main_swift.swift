// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func getCounts(_ s: String) -> [Character: Int] {
    var counts: [Character: Int] = [:]
    for c in s {
        counts[c, default: 0] += 1
    }
    return counts
}

let chars = "NDEOKGELW".lowercased()
let gridCount = getCounts(chars)
let mid = Array(chars)[4]

guard let content = try? String(contentsOfFile: "rsc/unixdict.txt", encoding: .utf8) else {
    print("Error: Could not read rsc/unixdict.txt")
    exit(1)
}

var found: [String] = []
for w in content.lowercased().split(whereSeparator: { $0 == "\n" || $0 == "\r" || $0 == " " || $0 == "\t" }) {
    let word = String(w)
    if word.count < 3 || word.count > 9 { continue }
    if !word.contains(mid) { continue }
    var ok = true
    for (c, n) in getCounts(word) {
        if (gridCount[c] ?? 0) < n { ok = false; break }
    }
    if ok { found.append(word) }
}
print("Found \(found.count) words:")
for w in found {
    print(w)
}
