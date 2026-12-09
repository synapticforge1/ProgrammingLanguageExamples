// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_rs.rs (Rosetta Code has no Swift solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let scores: [(score: Int, name: String)] = [
    (44, "Solomon"), (42, "Jason"), (42, "Errol"), (41, "Garry"), (41, "Bernard"), (41, "Barry"), (39, "Stephen"),
]
let n = scores.count
let names = ["scRank", "mcRank", "dRank", "oRank", "fRank"]
print("\nScores to be ranked (best first):")
for e in scores { print("        \(e.score) \(e.name)") }
for m in 0..<5 {
    print("\n\(names[m]):")
    var dense = 0
    for i in 0..<n {
        var lo = i, hi = i
        while lo > 0 && scores[lo - 1].score == scores[i].score { lo -= 1 }
        while hi < n - 1 && scores[hi + 1].score == scores[i].score { hi += 1 } // tied run [lo, hi]
        if i == lo { dense += 1 }
        let rank: String
        if m == 4 {
            rank = String(format: "%3.1f", Double(lo + hi + 2) / 2.0)
        } else {
            let r = m == 0 ? lo + 1 : m == 1 ? hi + 1 : m == 2 ? dense : i + 1
            rank = String(format: "%3d", r)
        }
        print("  \(rank), [\(scores[i].score), '\(scores[i].name)']")
    }
}
