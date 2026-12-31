// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// convert a phrase into a count of bigram tokens of its words
func tokenizetext(_ txt: String) -> [String: Int] {
    var tokens: [String: Int] = [:]
    for wrd in txt.lowercased().split(separator: " ", omittingEmptySubsequences: false) {
        let r = Array(wrd.unicodeScalars)
        if r.count == 1 {
            tokens[String(wrd), default: 0] += 1
        } else if r.count > 1 {
            for i in 0..<(r.count - 1) {
                var k = String.UnicodeScalarView()
                k.append(r[i]); k.append(r[i + 1])
                tokens[String(k), default: 0] += 1
            }
        }
    }
    return tokens
}

// Sorenson-Dice similarity of multisets
func sorensonDice(_ text1: String, _ text2: String) -> Double {
    let bc1 = tokenizetext(text1), bc2 = tokenizetext(text2)
    var inter = 0
    for (k, n) in bc1 { inter += min(n, bc2[k] ?? 0) }
    return 2.0 * Double(inter) / Double(bc1.values.reduce(0, +) + bc2.values.reduce(0, +))
}

let alltasks = try! String(contentsOfFile: "rsc/tasklist_sorenson.txt", encoding: .utf8).components(separatedBy: "\n")
for testtext in ["Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"] {
    // value descending, ties by task text descending (UTF-8 byte order)
    let taskvalues = alltasks.map { (sorensonDice(testtext, $0), $0) }.sorted { a, b in
        if a.0 != b.0 { return a.0 > b.0 }
        return Array(a.1.utf8).lexicographicallyPrecedes(Array(b.1.utf8)) == false && a.1 != b.1
    }
    print("\n\(testtext):")
    for (val, task) in taskvalues.prefix(5) {
        print("  " + String(format: "%.6f", val) + "  " + task)
    }
}
