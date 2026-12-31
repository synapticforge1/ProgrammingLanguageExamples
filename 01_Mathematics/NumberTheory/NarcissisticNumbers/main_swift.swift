// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code Swift solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Narcissistics {
    let maxLen: Int
    var power = [Int](repeating: 0, count: 10)
    var dsum: [Int]
    var count = [Int](repeating: 0, count: 10)
    var len = 0
    var results: [Int] = []

    init(_ maxLen: Int) {
        self.maxLen = maxLen
        self.dsum = [Int](repeating: 0, count: maxLen + 1)
    }

    func checkPerm() {
        var out = [Int](repeating: 0, count: 10)
        let s = String(dsum[0])
        for d in s.utf8 {
            let c = Int(d) - 48
            out[c] += 1
            if out[c] > count[c] { return }
        }
        if s.count == len { results.append(dsum[0]) }
    }

    func narc2(_ pos: Int, _ start: Int) {
        if pos == 0 {
            checkPerm()
            return
        }
        var d = start
        while true {
            dsum[pos - 1] = dsum[pos] + power[d]
            count[d] += 1
            narc2(pos - 1, d)
            count[d] -= 1
            if d == 0 { break }
            d -= 1
        }
    }

    func show(_ n: Int) {
        len = n
        results.removeAll()
        for i in 0..<power.count {
            var p = 1
            for _ in 0..<n { p *= i }
            power[i] = p
        }
        dsum[n] = 0
        narc2(n, 9)
        results.sort()
        var output = "length \(n): "
        for r in results { output += "\(r) " }
        print(output)
    }
}

let narc = Narcissistics(8)
for i in 1...narc.maxLen { narc.show(i) }
