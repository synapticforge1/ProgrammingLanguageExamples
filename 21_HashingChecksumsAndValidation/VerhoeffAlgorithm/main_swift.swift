// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let multiplicationTable: [[Int]] = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
]

let inv: [Int] = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9]

let permutationTable: [[Int]] = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
]

// Validation: true if the last digit of n is a correct check digit.
// Check digit mode: returns the check digit for n. n is a digit string (any length).
@discardableResult
func verhoeffChecksum(_ n: String, validate: Bool, terse: Bool, verbose: Bool) -> Int {
    if verbose {
        print("\n\(validate ? "Validation" : "Check digit") calculations for \(n):\n\n i  ni  p[i,ni]   c\n------------------")
    }
    var c = 0
    let dig = Array((validate ? n : n + "0").reversed())
    for i in 0..<dig.count {
        let ni = Int(String(dig[i]))!
        let p = permutationTable[i % 8][ni]
        c = multiplicationTable[c][p]
        if verbose {
            let idx = String(i)
            print("\(idx.count < 2 ? " " + idx : idx)  \(dig[i])      \(p)    \(c)")
        }
    }
    if verbose && !validate {
        print("\ninv(\(c)) = \(inv[c])")
    }
    if !terse {
        if validate {
            print("\nThe validation for '\(n)' is \(c == 0 ? "correct" : "incorrect").")
        } else {
            print("\nThe check digit for '\(n)' is \(inv[c]).")
        }
    }
    return validate ? (c == 0 ? 1 : 0) : inv[c]
}

let testCases: [(String, Bool, Bool, Bool)] = [
    ("236", false, false, true),
    ("2363", true, false, true),
    ("2369", true, false, true),
    ("12345", false, false, true),
    ("123451", true, false, true),
    ("123459", true, false, true),
    ("123456789012", false, false, false),
    ("1234567890120", true, false, false),
    ("1234567890129", true, false, false),
]

for (n, va, t, ve) in testCases {
    verhoeffChecksum(n, validate: va, terse: t, verbose: ve)
}
