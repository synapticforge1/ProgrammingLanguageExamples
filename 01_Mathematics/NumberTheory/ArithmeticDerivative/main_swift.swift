// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func primeFactors(_ n0: UInt64) -> [UInt64] {
    var n = n0
    var factors: [UInt64] = []
    if n < 2 { return factors }
    let inc: [UInt64] = [4, 2, 4, 2, 4, 6, 2, 6]
    while n % 2 == 0 {
        factors.append(2)
        n /= 2
    }
    while n % 3 == 0 {
        factors.append(3)
        n /= 3
    }
    while n % 5 == 0 {
        factors.append(5)
        n /= 5
    }
    var k: UInt64 = 7
    var i = 0
    while k * k <= n {
        if n % k == 0 {
            factors.append(k)
            n /= k
        } else {
            k += inc[i]
            i = (i + 1) % 8
        }
    }
    if n > 1 { factors.append(n) }
    return factors
}

func D(_ n: Double) -> Double {
    if n < 0 { return -D(-n) }
    if n < 2 { return 0 }
    var factors: [UInt64]
    if n < 1e19 {
        factors = primeFactors(UInt64(n))
    } else {
        let g = UInt64(n / 100)
        factors = primeFactors(g)
        factors.append(contentsOf: [2, 2, 5, 5])
    }
    let length = factors.count
    if length == 1 { return 1 }
    if length == 2 { return Double(factors[0] + factors[1]) }
    let first = Double(factors[0])
    let d = n / first
    return D(d) * first + d
}

var ad = [Int](repeating: 0, count: 200)
for n in -99...100 {
    ad[n + 99] = Int(D(Double(n)))
}
for n in 0..<200 {
    print(String(format: "%4d ", ad[n]), terminator: "")
    if (n + 1) % 10 == 0 { print("") }
}
print("")
var pow = 1.0
for m in 1...20 {
    pow *= 10
    print(String(format: "D(10^%2d) / 7 = %.0f", m, D(pow) / 7))
}
