// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in the standard library; Apple's GameplayKit has GKGaussianDistribution.
import Foundation

struct Minstd {
    var state: UInt64 = 1

    // the next uniform value, never 0
    mutating func uniform() -> Double {
        state = state * 48271 % 2147483647
        return Double(state) / 2147483647
    }
}

func normalValues(mean: Double, stddev: Double, size: Int) -> [Double] {
    var rng = Minstd()
    var data: [Double] = []
    while data.count < size {
        let r = stddev * sqrt(-2 * log(rng.uniform()))
        let angle = 2 * Double.pi * rng.uniform()
        data.append(mean + r * cos(angle))
        data.append(mean + r * sin(angle))
    }
    return Array(data.prefix(size))
}

let data = normalValues(mean: 50, stddev: 4, size: 100000)

let mn = data.reduce(0, +) / Double(data.count)
let sd = sqrt(data.reduce(0) { $0 + ($1 - mn) * ($1 - mn) } / Double(data.count))
let minVal = data.min()!
let maxVal = data.max()!
print(String(format: "Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values", mn, sd, maxVal, minVal, data.count))

// Histogram calculation
let binCount = 50
let binWidth = (maxVal - minVal) / Double(binCount)
var bins = [Int](repeating: 0, count: binCount)
for value in data {
    bins[min(Int((value - minVal) / binWidth), binCount - 1)] += 1 // the largest value lies on the last edge
}

print("Histogram data:")
for (index, count) in bins.enumerated() {
    let binStart = minVal + Double(index) * binWidth
    print(String(format: "Bin %d: [%.2f, %.2f] Count: %d", index + 1, binStart, binStart + binWidth, count))
}
