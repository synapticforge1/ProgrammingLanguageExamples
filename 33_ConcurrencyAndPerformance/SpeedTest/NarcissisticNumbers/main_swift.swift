// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
import Foundation

// Swift has no power operator for integers.
func power(_ base: Int, _ exponent: Int) -> Int {
    var result = 1
    for _ in 0..<exponent { result *= base }
    return result
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
func byDivision(maxLen: Int) -> [Int] {
    var found: [Int] = []
    for length in 1...maxLen {
        let powers = (0...9).map { power($0, length) }
        for n in (length == 1 ? 0 : power(10, length - 1))..<power(10, length) {
            var rest = n
            var total = 0
            while rest > 0 {
                total += powers[rest % 10]
                rest /= 10
            }
            if total == n { found.append(n) }
        }
    }
    return found
}

// Tests every number; reads the digits from its text and computes each power again.
func byText(maxLen: Int) -> [Int] {
    var found: [Int] = []
    for n in 0..<power(10, maxLen) {
        let text = String(n).utf8
        var total = 0
        for c in text { total += power(Int(c) - 48, text.count) }
        if total == n { found.append(n) }
    }
    return found
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, a step chooses how often one digit occurs, and the ten digit counts are packed into one UInt64, 4 bits each.
// A table gives the packed counts of three digits at once, so the check is a few additions and one comparison.
struct Combinations {
    static let width = 15  // every sum is read as 15 digits, with zeros in front

    let length: Int
    let powers: [Int]
    let countsOf: [UInt64]  // the packed digit counts of 000 to 999
    var found: [Int] = []

    static func one(_ digit: Int) -> UInt64 { 1 << UInt64(4 * digit) }

    static func search(maxLen: Int) -> [Int] {
        let countsOf = (0..<1000).map { one($0 % 10) + one($0 / 10 % 10) + one($0 / 100) }
        return (1...maxLen).flatMap { length in
            var search = Combinations(length: length, powers: (0...9).map { power($0, length) }, countsOf: countsOf)
            search.extend(places: length, digit: 9, total: 0, counts: UInt64(width - length))
            return search.found
        }.sorted()
    }

    // Fills `places` more places with the digits from `digit` down to 0.
    mutating func extend(places: Int, digit: Int, total: Int, counts: UInt64) {
        var total = total
        var counts = counts
        for left in stride(from: places, through: 0, by: -1) {
            if digit == 1 {
                // After the ones, the places that are left hold zeros, which add nothing to the sum.
                check(total, counts + UInt64(left))
            } else {
                extend(places: left, digit: digit - 1, total: total, counts: counts)
            }
            total += powers[digit]
            counts += Self.one(digit)
        }
    }

    mutating func check(_ total: Int, _ counts: UInt64) {
        let (high, low) = total.quotientAndRemainder(dividingBy: 1_000_000_000)
        let own = countsOf[low % 1000] + countsOf[low / 1000 % 1000] + countsOf[low / 1_000_000]
            + countsOf[high % 1000] + countsOf[high / 1000 % 1000]
        // The counts include the zeros in front, so the length is tested too.
        if own == counts && String(total).count == length { found.append(total) }
    }
}

func report(_ name: String, _ search: (Int) -> [Int], maxLen: Int) {
    var found: [Int] = []
    let elapsed = ContinuousClock().measure { found = search(maxLen) }
    print("\(name), up to \(maxLen) digits: \(found.count) found")
    print(found.map(String.init).joined(separator: " "))
    let ms = String(format: "%.3f", elapsed / .milliseconds(1))
    FileHandle.standardError.write(Data("\(name), up to \(maxLen) digits: \(ms) ms\n".utf8))
}

report("Every number, by division", byDivision, maxLen: 6)
report("Every number, by text", byText, maxLen: 6)
report("Each combination of digits", Combinations.search, maxLen: 6)
report("Each combination of digits", Combinations.search, maxLen: 15)
