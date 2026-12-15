// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
import Foundation

// ---- the library ----
func hailstone(_ start: Int) -> [Int] {
    var n = start
    var seq = [n]
    while n > 1 {
        n = n & 1 == 1 ? 3 * n + 1 : n / 2
        seq.append(n)
    }
    return seq
}

// The library's own demo.
func libraryMain() {
    let h = hailstone(27)
    print("hailstone(27) has \(h.count) elements, starts with \(Array(h.prefix(4))) and ends with \(Array(h.suffix(4))).")
    var maxLen = 0
    var maxN = 0
    for i in 1..<100000 {
        let len = hailstone(i).count
        if len > maxLen {
            maxLen = len
            maxN = i
        }
    }
    print("Maximum length \(maxLen) was found for hailstone(\(maxN)) for numbers <100,000")
}

// ---- the client ----
libraryMain()

let upto = 100000
var freq = [Int: Int]()
for n in 1..<upto {
    freq[hailstone(n).count, default: 0] += 1
}
var bestLen = 0
var best = 0
for (len, count) in freq where count > best {
    best = count
    bestLen = len
}
print("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<\(upto), is \(bestLen). It occurs \(best) times.")
