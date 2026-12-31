// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used Double; the shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
import Foundation

let N = 128
let BASE: Int64 = 1000000000
typealias Big = [Int64]

func fromInt(_ v: Int64) -> Big {
    var r = Big(repeating: 0, count: N)
    r[0] = v
    return r
}

func mulSmall(_ x: Big, _ k: Int64) -> Big {
    var r = Big(repeating: 0, count: N)
    var c: Int64 = 0
    for i in 0..<N {
        let v = x[i] * k + c
        r[i] = v % BASE
        c = v / BASE
    }
    return r
}

func add(_ x: Big, _ y: Big) -> Big {
    var r = Big(repeating: 0, count: N)
    var c: Int64 = 0
    for i in 0..<N {
        let v = x[i] + y[i] + c
        r[i] = v % BASE
        c = v / BASE
    }
    return r
}

func cmp(_ x: Big, _ y: Big) -> Int {
    for i in stride(from: N - 1, through: 0, by: -1) where x[i] != y[i] {
        return x[i] < y[i] ? -1 : 1
    }
    return 0
}

func sub(_ x: inout Big, _ y: Big) {
    var borrow: Int64 = 0
    for i in 0..<N {
        var v = x[i] - y[i] - borrow
        if v < 0 { v += BASE; borrow = 1 } else { borrow = 0 }
        x[i] = v
    }
}

func calc(_ f: (Int) -> (Int64, Int64), _ n: Int) -> String {
    var p = fromInt(0)
    var q = fromInt(1)
    for ni in stride(from: n, through: 1, by: -1) {
        let (a, b) = f(ni)
        let np = mulSmall(q, b)
        q = add(mulSmall(q, a), p)
        p = np
    }
    var r = add(mulSmall(q, f(0).0), p)
    var digits = [Int](repeating: 0, count: 51)
    for k in 0..<51 {
        if k > 0 { r = mulSmall(r, 10) }
        var dg = 0
        while cmp(r, q) >= 0 { sub(&r, q); dg += 1 }
        digits[k] = dg
    }
    let c = cmp(mulSmall(r, 2), q)
    if c > 0 || (c == 0 && digits[50] % 2 == 1) {
        for k in stride(from: 50, through: 0, by: -1) {
            digits[k] += 1
            if digits[k] < 10 { break }
            digits[k] = 0
        }
    }
    var s = "\(digits[0])."
    for k in 1..<51 { s += String(digits[k]) }
    return s
}

let sqrt2: (Int) -> (Int64, Int64) = { n in (n > 0 ? 2 : 1, 1) }
let napier: (Int) -> (Int64, Int64) = { n in (Int64(n > 0 ? n : 2), Int64(n > 1 ? n - 1 : 1)) }
let pi: (Int) -> (Int64, Int64) = { n in (n > 0 ? 6 : 3, Int64((2 * n - 1) * (2 * n - 1))) }

print("sqrt(2) ~ " + calc(sqrt2, 200))
print("e       ~ " + calc(napier, 200))
print("pi      ~ " + calc(pi, 200))
