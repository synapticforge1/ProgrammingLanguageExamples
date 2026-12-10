// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Array.sort() (introsort/timsort hybrid) otherwise.
import Foundation

func eprint(_ s: String, terminator: String = "\n") {
    FileHandle.standardError.write((s + terminator).data(using: .utf8)!)
}

func builtinSort(_ a: inout [Int32]) { a.sort() }

func radixSort(_ a: inout [Int32], _ mx: Int32) {
    let n = a.count
    var tmp = [Int32](repeating: 0, count: n)
    var inA = true  // true when the current data lives in `a`
    var shift: Int32 = 0
    while shift < 32 && (mx >> shift) > 0 {
        var cnt = [Int](repeating: 0, count: 257)
        if inA {
            for i in 0..<n { cnt[Int((a[i] >> shift) & 255) + 1] += 1 }
            for i in 0..<256 { cnt[i + 1] += cnt[i] }
            for i in 0..<n {
                let k = Int((a[i] >> shift) & 255)
                tmp[cnt[k]] = a[i]
                cnt[k] += 1
            }
        } else {
            for i in 0..<n { cnt[Int((tmp[i] >> shift) & 255) + 1] += 1 }
            for i in 0..<256 { cnt[i + 1] += cnt[i] }
            for i in 0..<n {
                let k = Int((tmp[i] >> shift) & 255)
                a[cnt[k]] = tmp[i]
                cnt[k] += 1
            }
        }
        inA.toggle()
        shift += 8
    }
    if !inA { a = tmp }
}

func engineSort(_ a: inout [Int32]) {
    let n = a.count
    var isSorted = true
    var isRev = true
    var mn = a[0]
    var mx = a[0]
    for i in 1..<n {
        if a[i] < a[i - 1] { isSorted = false }
        if a[i] > a[i - 1] { isRev = false }
        if a[i] < mn { mn = a[i] }
        if a[i] > mx { mx = a[i] }
    }
    if isSorted { return }
    if isRev { a.reverse(); return }
    if Int64(mx) - Int64(mn) < Int64(n) * 5 && mn >= 0 {
        radixSort(&a, mx)
    } else {
        builtinSort(&a)
    }
}

func hybridSort(_ a: inout [Int32]) {
    let n = a.count
    if n < 10000 { builtinSort(&a); return }
    let f = a[0], m = a[n / 2], l = a[n - 1]
    let structured = (f <= m && m <= l) || (f >= m && m >= l)
    if structured { builtinSort(&a) } else { engineSort(&a) }
}

// Park-Miller "minstd": state starts at 1 for each size.
var seed: UInt64 = 0
func minstd() -> UInt32 {
    seed = seed * 48271 % 2147483647
    return UInt32(seed)
}

func makeData(_ scene: Int, _ size: Int) -> [Int32] {
    var d = [Int32](repeating: 0, count: size)
    seed = 1
    for i in 0..<size {
        switch scene {
        case 0: d[i] = 1
        case 1: d[i] = Int32(i)
        case 2: d[i] = Int32(minstd() % UInt32(size + 1))
        default: d[i] = Int32(size - i)
        }
    }
    return d
}

func pad(_ s: String, _ w: Int) -> String {
    s.count >= w ? s : s + String(repeating: " ", count: w - s.count)
}

let sizes = [1000, 10000, 100000, 1000000]
let scenes = ["ones", "ascending", "random", "descending"]
let names = ["Array_sort_builtin", "RADIX_ENGINE", "SWIFT_HYBRID"]
eprint(pad("Algorithm", 20) + sizes.map { " " + pad(String($0), 10) }.joined())
for sc in 0..<4 {
    eprint("\n--- Data: \(scenes[sc]) ---")
    var first = [[Int32]](repeating: [], count: 4)  // the first algorithm's result for each size
    var agree = [true, true, true, true]            // every result so far sorted and equal to the first
    for al in 0..<3 {
        var row = pad(names[al], 20)
        for (si, n) in sizes.enumerated() {
            var d = makeData(sc, n)
            var sum: Int64 = 0
            for v in d { sum += Int64(v) }
            let t0 = DispatchTime.now().uptimeNanoseconds
            switch al {
            case 0: builtinSort(&d)
            case 1: engineSort(&d)
            default: hybridSort(&d)
            }
            let t1 = DispatchTime.now().uptimeNanoseconds
            var sum2: Int64 = 0
            for i in 0..<n {
                sum2 += Int64(d[i])
                if i > 0 && d[i] < d[i - 1] { agree[si] = false }
            }
            if sum != sum2 { agree[si] = false }
            if al == 0 { first[si] = d } else if d != first[si] { agree[si] = false }
            row += pad(String(format: "%.4f", Double(t1 - t0) / 1e9), 11)
        }
        eprint(row)
    }
    for (si, n) in sizes.enumerated() {
        if !agree[si] { print("MISMATCH in \(scenes[sc]) \(n)"); exit(1) }
        var sum: Int64 = 0
        for v in first[si] { sum += Int64(v) }
        let pn = String(n)
        print(pad(scenes[sc], 10) + " " + String(repeating: " ", count: 7 - pn.count) + pn + ": sorted, sum \(sum), min \(first[si][0]), max \(first[si][n - 1])")
    }
}
print("All sorts agree.")
