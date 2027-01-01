// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
import Foundation

let billion: UInt64 = 1_000_000_000

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
func oneDigitAtATime(_ n: Int) -> String {
    let passes = n + 10
    var rest = [Int32](repeating: 2, count: passes * 10 / 3 + 10)
    var digits: [Int32] = []
    for _ in 0..<passes {
        var carry: Int32 = 0
        for i in stride(from: rest.count - 1, to: 0, by: -1) {
            let number = rest[i] * 10 + carry, odd = Int32(2 * i + 1)
            rest[i] = number % odd
            carry = number / odd * Int32(i)
        }
        let number = rest[0] * 10 + carry
        var digit = number / 10
        rest[0] = number % 10
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if digit == 10 {
            digit = 0
            var last = digits.count - 1
            while digits[last] == 9 {
                digits[last] = 0
                last -= 1
            }
            digits[last] += 1
        }
        digits.append(digit)
    }
    return digits.prefix(n).map(String.init).joined()
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
func nineDigitsAtATime(_ n: Int) -> String {
    let passes = (n + 7) / 9 + 1
    var rest = [UInt32](repeating: 2, count: passes * 30 + 10)
    var groups: [UInt64] = []
    for done in 0..<passes {
        var carry: UInt64 = 0
        for i in stride(from: (passes - done) * 30 + 9, to: 0, by: -1) {
            let number = UInt64(rest[i]) * billion + carry, odd = UInt64(2 * i + 1)
            let whole = number / odd
            rest[i] = UInt32(truncatingIfNeeded: number - whole * odd)
            carry = whole * UInt64(i)
        }
        if done == 0 {
            carry += 2 * billion // the first group is 3141592653
        } else if carry >= billion {
            carry -= billion
            var last = done - 1
            while groups[last] == billion - 1 {
                groups[last] = 0
                last -= 1
            }
            groups[last] += 1
        }
        groups.append(carry)
    }
    let digits = groups.map { group in
        let text = String(group)
        return String(repeating: "0", count: max(0, 9 - text.count)) + text
    }
    return String(digits.joined().prefix(n))
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
struct Mpz {
    var allocated: CInt = 0
    var size: CInt = 0
    var limbs: UnsafeMutableRawPointer?
}
typealias Number = UnsafeMutablePointer<Mpz>
@_silgen_name("__gmpz_init") func mpz_init(_ x: Number)
@_silgen_name("__gmpz_clear") func mpz_clear(_ x: Number)
@_silgen_name("__gmpz_import") func mpz_import(
    _ x: Number, _ count: Int, _ order: CInt, _ size: Int, _ endian: CInt, _ nails: Int, _ from: UnsafePointer<UInt64>)
@_silgen_name("__gmpz_mul") func mpz_mul(_ x: Number, _ a: Number, _ b: Number)
@_silgen_name("__gmpz_addmul") func mpz_addmul(_ x: Number, _ a: Number, _ b: Number)
@_silgen_name("__gmpz_submul") func mpz_submul(_ x: Number, _ a: Number, _ b: Number)
@_silgen_name("__gmpz_ui_pow_ui") func mpz_ui_pow_ui(_ x: Number, _ base: CUnsignedLong, _ exponent: CUnsignedLong)
@_silgen_name("__gmpz_sqrt") func mpz_sqrt(_ x: Number, _ a: Number)
@_silgen_name("__gmpz_tdiv_q") func mpz_tdiv_q(_ x: Number, _ a: Number, _ b: Number)
@_silgen_name("__gmpz_get_str") func mpz_get_str(_ text: UnsafeMutablePointer<CChar>, _ base: CInt, _ x: Number) -> UnsafePointer<CChar>

// An mpz_t that frees its memory at the end of its life. The operators change the number in place, so no new one is made.
final class Big {
    let number = Number.allocate(capacity: 1)

    init(_ value: UInt64) {
        number.initialize(to: Mpz())
        mpz_init(number)
        set(value)
    }
    deinit {
        mpz_clear(number)
        number.deallocate()
    }
    // mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
    func set(_ value: UInt64) {
        var value = value
        mpz_import(number, 1, -1, 8, 0, 0, &value)
    }
    static func *= (a: Big, b: Big) { mpz_mul(a.number, a.number, b.number) }
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
func addTerms(_ a: Int, _ b: Int) -> (p: Big, q: Big, t: Big) {
    if b - a <= 32 {
        let p = Big(1), q = Big(1), t = Big(0), factor = Big(0)
        for k in UInt64(a)..<UInt64(b) {
            if k > 0 {
                factor.set((6 * k - 5) * (2 * k - 1) * (6 * k - 1))
                p *= factor
                for value in [k * k * k, 10939058860032000] {
                    factor.set(value)
                    q *= factor
                    t *= factor
                }
            }
            factor.set(545140134 * k + 13591409)
            if k % 2 == 1 {
                mpz_submul(t.number, p.number, factor.number)
            } else {
                mpz_addmul(t.number, p.number, factor.number)
            }
        }
        return (p, q, t)
    }
    let middle = (a + b) / 2
    let left = addTerms(a, middle), right = addTerms(middle, b)
    left.t *= right.q
    mpz_addmul(left.t.number, left.p.number, right.t.number)
    left.p *= right.p
    left.q *= right.q
    return left
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
func allAtOnce(_ n: Int) -> String {
    let (_, q, t) = addTerms(0, n / 14 + 2)
    let root = Big(0)
    mpz_ui_pow_ui(root.number, 10, CUnsignedLong(2 * n + 10))
    root *= Big(10005)
    mpz_sqrt(root.number, root.number) // has 6 digits more than needed
    q *= root
    q *= Big(426880)
    t *= Big(1_000_000)
    mpz_tdiv_q(q.number, q.number, t.number)
    return withUnsafeTemporaryAllocation(of: CChar.self, capacity: n + 2) { text in
        String(cString: mpz_get_str(text.baseAddress!, 10, q.number))
    }
}

func report(_ name: String, _ n: Int, _ piDigits: (Int) -> String) {
    var digits = ""
    let elapsed = ContinuousClock().measure { digits = piDigits(n) }
    let sum = digits.utf8.reduce(0) { $0 + Int($1) - 48 }
    print("\(name), \(n) digits: ends in \(digits.suffix(10)), sum of the digits = \(sum)")
    let ms = String(format: "%.3f", elapsed / .milliseconds(1))
    FileHandle.standardError.write(Data("\(name), \(n) digits: \(ms) ms\n".utf8))
}

report("One digit at a time", 1000, oneDigitAtATime)
report("Nine digits at a time", 1000, nineDigitsAtATime)
report("All at once", 1000, allAtOnce)
report("All at once", 10000, allAtOnce)
