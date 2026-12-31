// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func deranged(_ a: [UInt8], _ b: [UInt8]) -> Bool {
    if a.count != b.count { return false }
    for i in 0..<a.count where a[i] == b[i] { return false }
    return true
}

guard let text = try? String(contentsOfFile: "rsc/unixdict.txt", encoding: .utf8) else {
    print("Error: could not read rsc/unixdict.txt")
    exit(0)
}
let words = text.components(separatedBy: "\n")

var m: [String: [String]] = [:]
var bestLen = 0
var w1 = "", w2 = ""

for w in words {
    // don't bother: too short to beat current record
    if w.utf8.count <= bestLen { continue }

    // save strings in map, with sorted string as key
    let k = String(w.sorted())

    guard let group = m[k] else {
        m[k] = [w]
        continue
    }

    for c in group {
        if deranged(Array(w.utf8), Array(c.utf8)) {
            bestLen = w.utf8.count
            w1 = c
            w2 = w
            break
        }
    }

    m[k]!.append(w)
}

print("\(w1) \(w2)")
