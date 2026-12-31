// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data: RC's isqrt uses the BigInt package, which is not available here and Swift has no big integer, so a small 256-bit unsigned integer (eight 32-bit limbs; 7^73 needs 205 bits) stands in. The tables are main_py.py's. See ATTRIBUTION.md.
import Foundation

let limbs = 8

// little-endian 32-bit limbs
struct Big {
    var w = [UInt32](repeating: 0, count: limbs)
    init(_ v: UInt32 = 0) { w[0] = v }

    func cmp(_ b: Big) -> Int {
        for i in stride(from: limbs - 1, through: 0, by: -1) {
            if w[i] != b.w[i] { return w[i] < b.w[i] ? -1 : 1 }
        }
        return 0
    }
    func plus(_ b: Big) -> Big {
        var r = Big()
        var carry: UInt64 = 0
        for i in 0..<limbs {
            let s = UInt64(w[i]) + UInt64(b.w[i]) + carry
            r.w[i] = UInt32(truncatingIfNeeded: s)
            carry = s >> 32
        }
        return r
    }
    // self - b, for self >= b
    func minus(_ b: Big) -> Big {
        var r = Big()
        var borrow: Int64 = 0
        for i in 0..<limbs {
            var d = Int64(w[i]) - Int64(b.w[i]) - borrow
            borrow = d < 0 ? 1 : 0
            if d < 0 { d += 4294967296 }
            r.w[i] = UInt32(d)
        }
        return r
    }
    func shl2() -> Big {
        var r = Big()
        var carry: UInt32 = 0
        for i in 0..<limbs {
            r.w[i] = (w[i] << 2) | carry
            carry = w[i] >> 30
        }
        return r
    }
    func shr(_ k: UInt32) -> Big {   // 0 < k < 32
        var r = Big()
        for i in 0..<limbs {
            let hi: UInt32 = i + 1 < limbs ? w[i + 1] : 0
            r.w[i] = (w[i] >> k) | (hi << (32 - k))
        }
        return r
    }
    func times(_ m: UInt32) -> Big {
        var r = Big()
        var carry: UInt64 = 0
        for i in 0..<limbs {
            let p = UInt64(w[i]) * UInt64(m) + carry
            r.w[i] = UInt32(truncatingIfNeeded: p)
            carry = p >> 32
        }
        return r
    }
    // divides in place, returns the remainder
    mutating func divmod(_ d: UInt32) -> UInt32 {
        var rem: UInt64 = 0
        for i in stride(from: limbs - 1, through: 0, by: -1) {
            let cur = (rem << 32) | UInt64(w[i])
            w[i] = UInt32(cur / UInt64(d))
            rem = cur % UInt64(d)
        }
        return UInt32(rem)
    }
}

func integerSquareRoot(_ num: Big) -> Big {
    var x = num
    let one = Big(1)
    var q = one
    while q.cmp(x) <= 0 {
        q = q.shl2()
    }
    var r = Big(0)
    while q.cmp(one) > 0 {
        q = q.shr(2)
        let s = r.plus(q)             // t = x - r - q
        let ok = x.cmp(s) >= 0        // t >= 0
        r = r.shr(1)
        if ok {
            x = x.minus(s)
            r = r.plus(q)
        }
    }
    return r
}

func pad(string: String, width: Int) -> String {
    if string.count >= width {
        return string
    }
    return String(repeating: " ", count: width - string.count) + string
}

func commatize(_ num: Big) -> String {
    var n = num
    var digits = [Character]()
    repeat {
        digits.append(Character(UnicodeScalar(UInt8(48 + n.divmod(10)))))
    } while n.cmp(Big(0)) != 0
    digits.reverse()
    var result = String()
    var i = 0
    for ch in digits {
        if i > 0 && (digits.count - i) % 3 == 0 {
            result += ","
        }
        result.append(ch)
        i += 1
    }
    return result
}

print("The integer square root of integers from 0 to 65 are:")
var line = ""
for n in 0...65 {
    line += "\(integerSquareRoot(Big(UInt32(n))).w[0]) "
}
print(line)

print("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:")
print("power                                    7 ^ power                                                 integer square root")
print("----- --------------------------------------------------------------------------------- -----------------------------------------")
var p = Big(7)
for n in stride(from: 1, through: 73, by: 2) {
    print("\(pad(string: String(n), width: 2)) \(pad(string: commatize(p), width: 84))   \(pad(string: commatize(integerSquareRoot(p)), width: 41))")
    p = p.times(49)
}
