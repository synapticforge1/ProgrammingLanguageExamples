// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
func wordle(answer: String, guess: String) -> [Int]? {
    guard answer.count == guess.count else {
        return nil
    }
    var a = Array(answer)
    let g = Array(guess)
    let n = a.count
    var result = Array(repeating: 0, count: n)
    for i in 0..<n {
        if g[i] == a[i] {
            a[i] = "\0"
            result[i] = 2
        }
    }
    for i in 0..<n {
        if result[i] == 2 { continue }
        if let j = a.firstIndex(of: g[i]) {
            a[j] = "\0"
            result[i] = 1
        }
    }
    return result
}

func wordleReport(_ target: String, _ guess: String) -> String {
    let names = ["gray", "amber", "green"]
    if target.count != 5 { return "\(target): Expected 5 character target." }
    if guess.count != 5 { return "\(guess): Expected 5 character guess." }
    let scores = wordle(answer: target, guess: guess)!
    return "\(target) -> \(guess) -> \(scores) -> " + scores.map { names[$0] }.joined(separator: " ")
}

let pairs = [("ALLOW", "LOLLY"), ("CHANT", "LATTE"), ("ROBIN", "ALERT"),
             ("ROBIN", "SONIC"), ("ROBIN", "ROBIN"), ("BULLY", "LOLLY"),
             ("ADAPT", "SÅLÅD"), ("Ukraine", "Ukraíne"), ("BBAAB", "BBBBBAA"),
             ("BBAABBB", "AABBBAA")]
print("Target -> Guess -> Scores\n")
for pair in pairs {
    print(wordleReport(pair.0, pair.1))
}
