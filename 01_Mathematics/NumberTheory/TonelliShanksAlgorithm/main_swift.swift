// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC solution uses UInt64, which overflows on the 50-digit test case, and Swift has no big integer (UInt128 is too
// small for p). So UInt64 becomes Big, the minimal arithmetic the algorithm needs: a 192-bit unsigned number
// (6 x 32-bit limbs) with add, subtract, compare and divide by a small number, and the RC multiplyModulus as
// double-and-add (p is 167 bits, so every sum stays below 2^168). Output is main_py.py's.
struct Big {
    static let limbs = 6
    var w = [UInt32](repeating: 0, count: Big.limbs) // little-endian

    init(_ v: UInt32 = 0) { w[0] = v }
    init(_ s: String) {
        for c in s.utf8 { mulSmallAdd(10, UInt32(c - 48)) }
    }

    // self = self * m + a
    mutating func mulSmallAdd(_ m: UInt32, _ a: UInt32) {
        var carry = UInt64(a)
        for i in 0..<Big.limbs {
            let t = UInt64(w[i]) * UInt64(m) + carry
            w[i] = UInt32(truncatingIfNeeded: t)
            carry = t >> 32
        }
    }

    // self = self / m, returns the remainder
    @discardableResult
    mutating func divSmall(_ m: UInt32) -> UInt32 {
        var rem: UInt64 = 0
        for i in stride(from: Big.limbs - 1, through: 0, by: -1) {
            let t = (rem << 32) | UInt64(w[i])
            w[i] = UInt32(t / UInt64(m))
            rem = t % UInt64(m)
        }
        return UInt32(rem)
    }

    var isZero: Bool { !w.contains { $0 != 0 } }

    static func cmp(_ a: Big, _ b: Big) -> Int {
        for i in stride(from: limbs - 1, through: 0, by: -1) where a.w[i] != b.w[i] {
            return a.w[i] < b.w[i] ? -1 : 1
        }
        return 0
    }

    static func add(_ a: Big, _ b: Big) -> Big {
        var r = a
        var carry: UInt64 = 0
        for i in 0..<limbs {
            let t = UInt64(a.w[i]) + UInt64(b.w[i]) + carry
            r.w[i] = UInt32(truncatingIfNeeded: t)
            carry = t >> 32
        }
        return r
    }

    static func sub(_ a: Big, _ b: Big) -> Big { // a >= b
        var r = a
        var borrow: Int64 = 0
        for i in 0..<limbs {
            let t = Int64(a.w[i]) - Int64(b.w[i]) - borrow
            borrow = t < 0 ? 1 : 0
            r.w[i] = UInt32(truncatingIfNeeded: t)
        }
        return r
    }

    static func addMod(_ a: Big, _ b: Big, _ n: Big) -> Big { // a, b < n
        let s = add(a, b)
        return cmp(s, n) >= 0 ? sub(s, n) : s
    }

    var decimal: String {
        var x = self
        var digits: [UInt8] = []
        repeat { digits.append(48 + UInt8(x.divSmall(10))) } while !x.isZero
        return String(decoding: digits.reversed(), as: UTF8.self)
    }
}

struct Pair {
    let n: String
    let p: String
}

struct Solution {
    let root1: Big
    let root2: Big
    let isSquare: Bool
}

func multiplyModulus(_ a: Big, _ b: Big, modulus: Big) -> Big {
    var r = Big()
    for i in stride(from: Big.limbs * 32 - 1, through: 0, by: -1) {
        r = Big.addMod(r, r, modulus)
        if (b.w[i / 32] >> UInt32(i % 32)) & 1 == 1 { r = Big.addMod(r, a, modulus) }
    }
    return r
}

func powerModulus(_ base: Big, _ exponent: Big, modulus: Big) -> Big {
    var base = base
    var exponent = exponent
    var result = Big(1)
    while !exponent.isZero {
        if exponent.w[0] & 1 == 1 {
            result = multiplyModulus(result, base, modulus: modulus)
        }
        base = multiplyModulus(base, base, modulus: modulus)
        exponent.divSmall(2)
    }
    return result
}

func legendre(_ a: Big, _ p: Big) -> Big {
    var e = Big.sub(p, Big(1)) // (p - 1) / 2
    e.divSmall(2)
    return powerModulus(a, e, modulus: p)
}

func tonelliShanks(_ n: Big, _ p: Big) -> Solution {
    let one = Big(1)
    let pm1 = Big.sub(p, one)
    if Big.cmp(legendre(n, p), one) != 0 {
        return Solution(root1: Big(), root2: Big(), isSquare: false)
    }

    // Factor out powers of 2 from p - 1
    var q = pm1
    var s: UInt64 = 0
    while q.w[0] & 1 == 0 {
        q.divSmall(2)
        s += 1
    }

    if s == 1 {
        var e = Big.add(p, one) // (p + 1) / 4
        e.divSmall(4)
        let result = powerModulus(n, e, modulus: p)
        return Solution(root1: result, root2: Big.sub(p, result), isSquare: true)
    }

    // Find a non-square z such as ( z | p ) = -1
    var z = Big(2)
    while Big.cmp(legendre(z, p), pm1) != 0 {
        z = Big.add(z, one)
    }

    var c = powerModulus(z, q, modulus: p)
    var t = powerModulus(n, q, modulus: p)
    var m = s
    var e = Big.add(q, one) // (q + 1) / 2
    e.divSmall(2)
    var result = powerModulus(n, e, modulus: p)

    while Big.cmp(t, one) != 0 {
        var i: UInt64 = 1
        var z = multiplyModulus(t, t, modulus: p)
        while Big.cmp(z, one) != 0 && i < m - 1 {
            i += 1
            z = multiplyModulus(z, z, modulus: p)
        }
        var b = c // c ^ (2 ^ (m - i - 1)) by repeated squaring
        var k = m - i - 1
        while k > 0 {
            b = multiplyModulus(b, b, modulus: p)
            k -= 1
        }
        c = multiplyModulus(b, b, modulus: p)
        t = multiplyModulus(t, c, modulus: p)
        m = i
        result = multiplyModulus(result, b, modulus: p)
    }

    return Solution(root1: result, root2: Big.sub(p, result), isSquare: true)
}

let tests: [Pair] = [
    Pair(n: "10", p: "13"),
    Pair(n: "56", p: "101"),
    Pair(n: "1030", p: "10009"),
    Pair(n: "44402", p: "100049"),
    Pair(n: "665820697", p: "1000000009"),
    Pair(n: "881398088036", p: "1000000000039"),
    Pair(n: "41660815127637347468140745042827704103445750172002", p: "100000000000000000000000000000000000000000000000577")
]

for test in tests {
    let solution = tonelliShanks(Big(test.n), Big(test.p))
    print("n = \(test.n) p = \(test.p)")
    if solution.isSquare {
        print("\t  roots : \(solution.root1.decimal) \(solution.root2.decimal)")
    } else {
        print("\t  no solution exists")
    }
}
