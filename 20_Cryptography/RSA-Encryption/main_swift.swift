// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no big integer (UInt128 is too small for n), so this file holds the minimal arithmetic the task needs:
// a 192-bit unsigned number (6 x 32-bit limbs) with add, subtract, compare, multiply and divide by a small number,
// and modular multiplication by double-and-add (n is 143 bits, so every sum stays below 2^144).
struct Big {
    static let limbs = 6
    var w = [UInt32](repeating: 0, count: Big.limbs) // little-endian

    init() {}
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

    static func mulMod(_ a: Big, _ b: Big, _ n: Big) -> Big {
        var r = Big()
        for i in stride(from: limbs * 32 - 1, through: 0, by: -1) {
            r = addMod(r, r, n)
            if (b.w[i / 32] >> UInt32(i % 32)) & 1 == 1 { r = addMod(r, a, n) }
        }
        return r
    }

    static func powMod(_ base: Big, _ exp: Big, _ n: Big) -> Big {
        var base = base, exp = exp
        var result = Big()
        result.w[0] = 1
        while !exp.isZero {
            if exp.w[0] & 1 == 1 { result = mulMod(result, base, n) }
            base = mulMod(base, base, n)
            _ = exp.divSmall(2)
        }
        return result
    }

    var decimal: String {
        var x = self
        var digits: [UInt8] = []
        repeat { digits.append(48 + UInt8(x.divSmall(10))) } while !x.isZero
        return String(decoding: digits.reversed(), as: UTF8.self)
    }
}

func show(_ label: String, _ value: String) {
    print(label + String(repeating: " ", count: 24 - label.count) + " " + value)
}

let n = Big("9516311845790656153499716760847001433441357") // p*q = modulus
let e = Big("65537")
let d = Big("5617843187844953170308463622230283376298685")

let message = "Rosetta Code!"
show("message", message)

var hex = "b'"
var pt = Big()
for c in message.utf8 {
    let h = String(c, radix: 16)
    hex += (h.count < 2 ? "0" : "") + h
    pt.mulSmallAdd(256, UInt32(c))
}
hex += "'"
show("hex data", hex)

show("plain text integer", pt.decimal)
if Big.cmp(pt, n) > 0 { fatalError("plain text too large for key") }

let ct = Big.powMod(pt, e, n)
show("encrypted text integer", ct.decimal)

var dt = Big.powMod(ct, d, n)
show("decrypted text integer", dt.decimal)

var bytes: [UInt8] = []
while !dt.isZero { bytes.append(UInt8(dt.divSmall(256))) }
show("message", String(decoding: bytes.reversed(), as: UTF8.self))
