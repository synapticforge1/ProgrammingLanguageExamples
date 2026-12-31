// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
let m: Int64 = 2147483647
var state: Int64 = 1

func dice5() -> Int {
    state = state * 48271 % m
    return 1 + Int(state * 5 / m)
}

func padded(_ n: Int) -> String {
    let s = String(n)
    return String(repeating: " ", count: max(0, 5 - s.count)) + s
}

func checkDist(_ gen: () -> Int, _ nRepeats: Int, tolerance: Double = 0.5) {
    var occurs: [Int: Int] = [:]
    for _ in 0..<nRepeats {
        occurs[gen(), default: 0] += 1
    }

    let expected = nRepeats / occurs.count
    let maxError = Int(Double(expected) * tolerance / 100.0)
    print("Repetitions = \(nRepeats), Expected = \(expected)")
    print("Tolerance = \(tolerance)%, Max Error = \(maxError)\n")
    print("Integer   Occurrences   Error  Acceptable")
    var allAcceptable = true
    for k in occurs.keys.sorted() {
        let v = occurs[k]!
        let error = abs(v - expected)
        let acceptable = error <= maxError ? "Yes" : "No"
        if acceptable == "No" { allAcceptable = false }
        print("  \(k)        \(padded(v))      \(padded(error))     \(acceptable)")
    }

    print("\nAcceptable overall: \(allAcceptable ? "Yes" : "No")")
}

checkDist(dice5, 1_000_000)
print()
checkDist(dice5, 100_000)
