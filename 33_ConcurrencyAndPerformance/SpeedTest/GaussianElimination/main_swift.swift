// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
import Foundation

typealias Numbers = UnsafeMutablePointer<Double>

// n rows of n + 1 numbers, one after another. Plain memory instead of an array: without bounds checks the compiler can use
// vector instructions.
final class Equations {
    let n: Int
    let width: Int
    private let numbers: Numbers

    // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    init(_ n: Int) {
        self.n = n
        width = n + 1
        numbers = .allocate(capacity: n * (n + 1))
        var seed = 1
        for i in 0..<n {
            var total = 0
            for j in 0..<n {
                seed = seed * 48271 % 2147483647
                let number = seed % 2001 - 1000
                row(i)[j] = Double(number)
                total += number * (j % 10 + 1)
            }
            row(i)[n] = Double(total)
        }
    }

    deinit { numbers.deallocate() }

    func row(_ i: Int) -> Numbers { numbers + i * width }

    // Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
    func pivot(_ k: Int, from: Int) {
        var best = k
        for i in k + 1..<max(n, k + 1) where abs(row(i)[k]) > abs(row(best)[k]) { best = i }
        if best == k { return }
        let a = row(k), b = row(best)
        for j in from..<width { (a[j], b[j]) = (b[j], a[j]) }
    }

    // Finds the answers from the last one to the first.
    func answers() -> [Double] {
        var x = [Double](repeating: 0, count: n)
        for i in (0..<n).reversed() {
            var rest = row(i)[n]
            for j in i + 1..<n + 1 where j < n { rest -= row(i)[j] * x[j] }
            x[i] = rest / row(i)[i]
        }
        return x
    }
}

// row -= factor * top, for the columns in the range
func subtract(_ row: Numbers, _ top: Numbers, _ factor: Double, _ columns: Range<Int>) {
    for j in columns { row[j] -= factor * top[j] }
}

// Clears one column at a time.
func rowByRow(_ e: Equations) {
    for k in 0..<e.n {
        e.pivot(k, from: k)
        let top = e.row(k)
        for i in k + 1..<max(e.n, k + 1) {
            let row = e.row(i)
            subtract(row, top, row[k] / top[k], k + 1..<e.width)
        }
    }
}

// Takes eight rows from one, each times its factor. The eight rows lie one after another, w numbers apart. A SIMD8 holds eight
// numbers of a row.
func subtractEight(_ row: Numbers, _ tops: Numbers, _ factors: Numbers, _ w: Int, from: Int) {
    func eight(_ p: Numbers) -> SIMD8<Double> { UnsafeRawPointer(p).loadUnaligned(as: SIMD8<Double>.self) }
    let f = eight(factors)
    var j = from
    while j + 8 <= w {
        let t = tops + j
        var numbers = eight(row + j)
        numbers -= f[0] * eight(t)
        numbers -= f[1] * eight(t + w)
        numbers -= f[2] * eight(t + 2 * w)
        numbers -= f[3] * eight(t + 3 * w)
        numbers -= f[4] * eight(t + 4 * w)
        numbers -= f[5] * eight(t + 5 * w)
        numbers -= f[6] * eight(t + 6 * w)
        numbers -= f[7] * eight(t + 7 * w)
        UnsafeMutableRawPointer(row + j).storeBytes(of: numbers, as: SIMD8<Double>.self)
        j += 8
    }
    while j < w {
        for m in 0..<8 { row[j] -= f[m] * tops[m * w + j] }
        j += 1
    }
}

// Clears eight columns at a time.
func eightColumns(_ e: Equations) {
    for first in stride(from: 0, to: e.n, by: 8) {
        let last = min(first + 8, e.n)
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for k in first..<last {
            e.pivot(k, from: first)
            let top = e.row(k)
            for i in k + 1..<max(e.n, k + 1) {
                let row = e.row(i)
                row[k] /= top[k]
                subtract(row, top, row[k], k + 1..<last)
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for i in first + 1..<last {
            for k in first..<i { subtract(e.row(i), e.row(k), e.row(i)[k], last..<e.width) }
        }
        for i in last..<e.n { subtractEight(e.row(i), e.row(first), e.row(i) + first, e.width, from: last) }
    }
}

func report(_ name: String, _ n: Int, _ eliminate: (Equations) -> Void) {
    let e = Equations(n)
    var x: [Double] = []
    let elapsed = ContinuousClock().measure {
        eliminate(e)
        x = e.answers()
    }
    let worst = x.enumerated().map { abs($1 - Double($0 % 10 + 1)) }.max()!
    let verdict = worst < 1e-9 ? "below" : "NOT below"
    let total = String(format: "%.6f", x.reduce(0, +))
    print("\(name), \(n) equations: sum of the answers = \(total), largest error \(verdict) 0.000000001")
    let ms = String(format: "%.3f", elapsed / .milliseconds(1))
    FileHandle.standardError.write(Data("\(name), \(n) equations: \(ms) ms\n".utf8))
}

report("Row by row", 500, rowByRow)
report("Fastest form", 500, eightColumns)
