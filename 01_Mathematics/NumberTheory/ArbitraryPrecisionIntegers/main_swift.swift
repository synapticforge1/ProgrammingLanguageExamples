// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Transliterated from main_py.py (Rosetta Code has no Swift solution); Swift has no big integer type, so the power uses a small digit-array integer (base 10^9 limbs). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let base: UInt64 = 1_000_000_000

// little-endian base-10^9 limbs
func square(_ a: [UInt32]) -> [UInt32] {
    let n = a.count
    var r = [UInt32](repeating: 0, count: n * 2)
    r.withUnsafeMutableBufferPointer { rp in
        a.withUnsafeBufferPointer { ap in
            for i in 0..<n {
                var carry: UInt64 = 0
                let ai = UInt64(ap[i])
                for j in 0..<n {
                    let cur = UInt64(rp[i + j]) + ai * UInt64(ap[j]) + carry
                    rp[i + j] = UInt32(cur % base)
                    carry = cur / base
                }
                rp[i + n] = UInt32(carry)
            }
        }
    }
    while r.count > 1 && r[r.count - 1] == 0 { r.removeLast() }
    return r
}

var a: [UInt32] = [5]
for _ in 0..<18 { a = square(a) }   // 5^(2^18) = 5^(4^(3^2))

var s = String(a[a.count - 1])
var i = a.count - 2
while i >= 0 {
    let t = String(a[i])
    s += String(repeating: "0", count: 9 - t.count) + t
    i -= 1
}
let digits = Array(s)
let first20 = String(digits[0..<20])
let last20 = String(digits[(digits.count - 20)...])
print("5**4**3**2 = \(first20)...\(last20) and has \(digits.count) digits")
