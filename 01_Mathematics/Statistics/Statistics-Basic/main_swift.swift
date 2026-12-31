// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
import Foundation

var state = 1

func nextNumber() -> Double {
    state = state * 48271 % 2147483647
    return Double(state) / 2147483647
}

func sd1(_ numbers: [Double]) -> (Double, Double) {
    if numbers.isEmpty { return (0, 0) }
    let mean = numbers.reduce(0, +) / Double(numbers.count)
    let sd = (numbers.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(numbers.count)).squareRoot()
    return (sd, mean)
}

func sd2(_ numbers: [Double]) -> (Double, Double) {
    if numbers.isEmpty { return (0, 0) }
    var sx = 0.0, sxx = 0.0, n = 0.0
    for x in numbers {
        sx += x
        sxx += x * x
        n += 1
    }
    let sd = (n * sxx - sx * sx).squareRoot() / n
    return (sd, sx / n)
}

func histogram(_ numbers: [Double]) {
    var h = [Int](repeating: 0, count: 10)
    let maxwidth = 50 // characters
    for n in numbers {
        h[Int(n * 10)] += 1
    }
    let mx = h.max()!
    print()
    for (n, i) in h.enumerated() {
        print(String(format: "%3.1f: ", Double(n) / 10) + String(repeating: "+", count: i * maxwidth / mx))
    }
    print()
}

var size = 10
for _ in 1...5 {
    let n = (0..<size).map { _ in nextNumber() }
    print("\n##\n## \(size) numbers\n##")
    var (sd, mean) = sd1(n)
    print(String(format: "  Naive  method: sd: %8.6f, mean: %8.6f", sd, mean))
    (sd, mean) = sd2(n)
    print(String(format: "  Second method: sd: %8.6f, mean: %8.6f", sd, mean))
    histogram(n)
    size *= 10
}
