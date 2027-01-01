// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import Foundation

let MAXN = 7
typealias Bytes = [UInt8]

// All arrangements of the bytes of s by position, in lexicographic index order (like itertools.permutations).
func permutations(_ s: Bytes) -> [Bytes] {
    var out: [Bytes] = []
    var used = [Bool](repeating: false, count: s.count)
    var cur: Bytes = []
    func rec() {
        if cur.count == s.count {
            out.append(cur)
            return
        }
        for i in 0..<s.count {
            if used[i] { continue }
            used[i] = true
            cur.append(s[i])
            rec()
            cur.removeLast()
            used[i] = false
        }
    }
    rec()
    return out
}

func allChars(_ n: Int) -> Bytes { Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ".utf8.prefix(n)) }

func contains(_ hay: Bytes, _ needle: Bytes) -> Bool {
    let n = needle.count, h = hay.count
    if n > h { return false }
    var i = 0
    while i + n <= h {
        var j = 0
        while j < n && hay[i + j] == needle[j] { j += 1 }
        if j == n { return true }
        i += 1
    }
    return false
}

func check(_ sp: Bytes, _ allperms: [Bytes]) {
    for p in allperms where !contains(sp, p) {
        fatalError("Not every permutation is in the superpermutation")
    }
}

func sorted(_ perms: [Bytes]) -> [Bytes] { perms.sorted { $0.lexicographicallyPrecedes($1) } }

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
func sPerm0(_ n: Int) -> Bytes {
    let allperms = permutations(allChars(n))
    var sp = allperms[0]
    var tofind = Set(allperms.dropFirst())
    while !tofind.isEmpty {
        var done = false
        var skip = 1
        while skip < n && !done {
            let tail = Array(sp[(sp.count - n)...].prefix(skip))
            for trialAdd in permutations(tail) {
                let trialPerm = Array((sp + trialAdd).suffix(n))
                if tofind.contains(trialPerm) {
                    sp += trialAdd
                    tofind.remove(trialPerm)
                    done = true
                    break
                }
            }
            skip += 1
        }
        if !done { fatalError("no progress") }
    }
    check(sp, allperms)
    return sp
}

// Concatenate all perms, last to first, if not already part of the concatenation.
func sPerm1(_ n: Int) -> Bytes {
    let allperms = sorted(permutations(allChars(n)))
    var sp: Bytes = []
    for p in allperms.reversed() where !contains(sp, p) {
        sp += p
    }
    check(sp, allperms)
    return sp
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
func sPerm2(_ n: Int) -> Bytes {
    let allperms = sorted(permutations(allChars(n)))
    var sp: Bytes = []
    var lo = 0, hi = allperms.count  // perms[lo..<hi] remain
    while lo < hi {
        let a = allperms[lo]
        lo += 1
        if !contains(sp, a) { sp += a }
        if lo < hi {
            hi -= 1
            let b = allperms[hi]
            if !contains(sp, b) { sp += b }
        }
    }
    check(sp, allperms)
    return sp
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
func sPerm3(_ n: Int, _ sign: Int) -> Bytes {
    let allperms = sorted(permutations(allChars(n)))
    var perms = allperms
    var sp: Bytes = []
    while !perms.isEmpty {
        let lastn = sp.count < n ? sp : Array(sp.suffix(n))
        var best = 0
        var bestVal = Int.min
        for (i, p) in perms.enumerated() {
            var score = 0
            for j in 0..<min(p.count, lastn.count) where p[j] == lastn[j] { score += 1 }
            if sign * score > bestVal {
                bestVal = sign * score
                best = i
            }
        }
        let nxt = perms.remove(at: best)
        if !contains(sp, nxt) { sp += nxt }
    }
    check(sp, allperms)
    return sp
}

func sPerm3Max(_ n: Int) -> Bytes { sPerm3(n, 1) }
func sPerm3Min(_ n: Int) -> Bytes { sPerm3(n, -1) }

func printError(_ s: String) {
    fflush(stdout)
    FileHandle.standardError.write((s + "\n").data(using: .utf8)!)
}

func padLeft(_ s: String, _ w: Int) -> String {
    String(repeating: " ", count: max(0, w - s.count)) + s
}

let algos: [(name: String, doc: String, fn: (Int) -> Bytes)] = [
    ("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", sPerm0),
    ("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", sPerm1),
    ("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", sPerm2),
    ("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", sPerm3Max),
    ("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", sPerm3Min),
]
var longest: [Int] = []
var f = 1
for n in 0...MAXN {
    if n > 0 { f *= n }
    longest.append(f * n)
}

print("Generate a short Superpermutation of n characters A... as a string using various algorithms.")
var weights: [(String, Double)] = []
var runtimes: [(String, Double)] = []
for a in algos {
    print("\n###\n### \(a.name)\n###")
    print("\n\(a.doc)\n")
    var weight = 1.0
    var runtime = 0.0
    for n in 1...MAXN {
        let start = DispatchTime.now().uptimeNanoseconds
        let len = a.fn(n).count
        runtime += Double(DispatchTime.now().uptimeNanoseconds - start) / 1e9
        let r = Double(len) / Double(longest[n])
        let wt = r * r
        print(String(format: "  For N=%d: SP length %5d Max: %5d Weight: %5.2f", n, len, longest[n], wt))
        weight *= wt
    }
    weight = 1.0 / pow(weight, 1.0 / Double(MAXN))
    print(String(repeating: " ", count: 29) + " Overall Weight: " + String(format: "%5.2f", weight))
    weights.append((a.name, weight))
    printError("  \(a.name): " + String(format: "%.1f", runtime) + " seconds")
    runtimes.append((a.name, runtime))
}

print("\n###\n### Algorithms ordered by shortest superpermutations first\n###")
for (name, w) in weights.enumerated().sorted(by: { $0.element.1 != $1.element.1 ? $0.element.1 > $1.element.1 : $0.offset < $1.offset }).map({ $0.element }) {
    print(padLeft(name, 12) + " (" + String(format: "%.3f", w) + ")")
}

printError("\n###\n### Algorithms ordered by shortest runtime first\n###")
for (name, t) in runtimes.sorted(by: { $0.1 < $1.1 }) {
    printError(padLeft(name, 12) + " (" + String(format: "%.3f", t) + ")")
}
