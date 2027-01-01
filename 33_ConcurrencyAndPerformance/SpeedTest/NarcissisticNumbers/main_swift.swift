// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
struct Fitting {
    typealias Sum = SIMD4<Int>
    typealias Counts = SIMD16<Int8>

    static let partDigits = 15
    static let maxDigits = Sum.scalarCount * partDigits
    static let partLimit = 1_000_000_000_000_000

    let units = (0..<partDigits).map { power(10, partDigits - 1 - $0) }  // what one of each digit in a part is worth
    var powers = [Sum](repeating: Sum(0, 0, 0, 1), count: 10)
    var count = Counts()
    var length = 0
    var found: [String] = []  // with zeros in front, so that sorting texts sorts numbers

    static func search(maxLen: Int) -> [String] {
        var fitting = Fitting()
        for length in 1...maxLen {
            fitting.length = length
            for d in 0...9 { fitting.powers[d] = add(Sum(), fitting.powers[d], times: d) }
            fitting.fill(digit: 9, places: length, total: Sum(), fixed: 0, seen: Counts(), small: 0)
        }
        return fitting.found.sorted().map { text in String(text.dropLast().drop { $0 == "0" } + text.suffix(1)) }
    }

    // Returns sum + times * power.
    static func add(_ sum: Sum, _ power: Sum, times: Int) -> Sum {
        var result = Sum()
        var carry = 0
        for i in stride(from: 3, through: 0, by: -1) {
            let value = sum[i] + power[i] * times + carry
            carry = value / partLimit
            result[i] = value % partLimit
        }
        return result
    }

    func digit(of sum: Sum, at place: Int) -> Int {
        sum[place / Self.partDigits] / units[place % Self.partDigits] % 10
    }

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    mutating func fill(digit: Int, places: Int, total: Sum, fixed: Int, seen: Counts, small: Int) {
        let top = Self.add(total, powers[digit], times: places)
        let first = Self.maxDigits - length  // the place of the first digit; those before it must stay 0
        var (fixed, seen, small) = (fixed, seen, small)
        while fixed < Self.maxDigits {
            let d = self.digit(of: total, at: fixed)
            if d != self.digit(of: top, at: fixed) { break }
            if fixed < first {
                if d != 0 { return }
            } else {
                if d == 0 && fixed == first && length > 1 { return }
                seen[d] += 1
                if d > digit {
                    if seen[d] > count[d] { return }
                } else {
                    small += 1
                    if small > places { return }
                }
            }
            fixed += 1
        }
        if fixed == Self.maxDigits {  // the limits are equal, and every digit fits
            found.append((0..<fixed).map { String(self.digit(of: total, at: $0)) }.joined())
            return
        }
        let least = Int(seen[digit])
        small -= least
        for times in stride(from: least, through: places - small, by: 1) {
            count[digit] = Int8(times)
            let next = Self.add(total, powers[digit], times: times)
            fill(digit: digit - 1, places: places - times, total: next, fixed: fixed, seen: seen, small: small)
        }
    }
}

func report<T: LosslessStringConvertible>(_ name: String, _ search: (Int) -> [T], maxLen: Int) {
    var found: [T] = []
    let elapsed = ContinuousClock().measure { found = search(maxLen) }
    print("\(name), up to \(maxLen) digits: \(found.count) found")
    print(found.map { String($0) }.joined(separator: " "))
    let ms = String(format: "%.3f", elapsed / .milliseconds(1))
    FileHandle.standardError.write(Data("\(name), up to \(maxLen) digits: \(ms) ms\n".utf8))
}

report("Every number, by division", byDivision, maxLen: 6)
report("Every number, by text", byText, maxLen: 6)
report("Each combination of digits", Combinations.search, maxLen: 6)
report("Each combination of digits", Combinations.search, maxLen: 15)
report("Combinations that still fit", Fitting.search, maxLen: 15)
report("Combinations that still fit", Fitting.search, maxLen: 60)
