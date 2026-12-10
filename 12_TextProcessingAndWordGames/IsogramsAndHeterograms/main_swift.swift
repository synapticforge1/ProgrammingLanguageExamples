// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// Returns n when every character of the word is used exactly n times, else 0
func isogramLevel(_ word: String) -> Int {
    var counts: [Character: Int] = [:]
    for ch in word.lowercased() { counts[ch, default: 0] += 1 }
    guard let n = counts.values.first else { return 0 }
    return counts.values.allSatisfy { $0 == n } ? n : 0
}

func pyList(_ v: [String]) -> String {
    return "[" + v.map { "'\($0)'" }.joined(separator: ", ") + "]"
}

guard let input = try? String(contentsOfFile: "rsc/unixdict.txt", encoding: .utf8) else {
    print("Error: Could not find the file at rsc/unixdict.txt")
    exit(0)
}

var isograms: [Int: [String]] = [:]
for line in input.components(separatedBy: "\n") {
    let word = line.trimmingCharacters(in: .whitespacesAndNewlines)
    let n = isogramLevel(word)
    if n > 0 { isograms[n, default: []].append(word) }
}

// Longest first, then alphabetical (byte order, as the word list is ASCII)
for k in isograms.keys {
    isograms[k]!.sort { a, b in
        a.utf8.count != b.utf8.count ? a.utf8.count > b.utf8.count : a.utf8.lexicographicallyPrecedes(b.utf8)
    }
}

for k in isograms.keys.sorted(by: >) where k > 1 {
    print("(\(isograms[k]!.count)) \(k)-isograms: \(pyList(isograms[k]!))")
}

let minChars = 10
let large = (isograms[1] ?? []).filter { $0.count > minChars }
print("\n(\(large.count)) heterograms with more than \(minChars) chars:")
print(pyList(large))
