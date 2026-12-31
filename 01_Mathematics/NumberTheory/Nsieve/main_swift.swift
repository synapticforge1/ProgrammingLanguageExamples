// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
import Foundation

func nsieve(_ n: Int) {
    var count = 0
    var flags = [Bool](repeating: false, count: n)
    for i in 2..<n {
        if !flags[i] {
            count += 1
            var j = i << 1
            while j < n {
                flags[j] = true
                j += i
            }
        }
    }
    func pad(_ x: Int) -> String {
        let s = String(x)
        return String(repeating: " ", count: max(0, 8 - s.count)) + s
    }
    print("Primes up to \(pad(n)) \(pad(count))")
}

let n = CommandLine.arguments.count > 1 ? Int(CommandLine.arguments[1])! : 4
for i in 0..<3 {
    nsieve(10000 << (n - i))
}
