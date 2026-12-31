// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// lcoef[n][i]: coefficient of x^i in the Legendre polynomial of degree n
func legeCoef(_ N: Int) -> [[Double]] {
    var lcoef = [[Double]](repeating: [Double](repeating: 0, count: N + 1), count: N + 1)
    lcoef[0][0] = 1
    lcoef[1][1] = 1
    for n in 2...N {
        let d = Double(n)
        lcoef[n][0] = -(d - 1) * lcoef[n - 2][0] / d
        for i in 1...n {
            lcoef[n][i] = ((2 * d - 1) * lcoef[n - 1][i - 1] - (d - 1) * lcoef[n - 2][i]) / d
        }
    }
    return lcoef
}

// Horner's rule, from the highest power down
func legeEval(_ c: [Double], _ x: Double) -> Double {
    c.reversed().reduce(0) { $0 * x + $1 }
}

func legeDiff(_ lcoef: [[Double]], _ n: Int, _ x: Double) -> Double {
    Double(n) * (x * legeEval(lcoef[n], x) - legeEval(lcoef[n - 1], x)) / (x * x - 1)
}

func legeRoots(_ N: Int) -> [(root: Double, weight: Double)] {
    let lcoef = legeCoef(N)
    return (1...N).map { i in
        var x = cos(Double.pi * (Double(i) - 0.25) / (Double(N) + 0.5))
        var x1: Double
        // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
        repeat {
            x1 = x
            x -= legeEval(lcoef[N], x) / legeDiff(lcoef, N, x)
        } while abs(x - x1) > 1e-14
        x1 = legeDiff(lcoef, N, x)
        return (x, 2 / ((1 - x * x) * x1 * x1))
    }
}

func legeInte(_ f: (Double) -> Double, _ a: Double, _ b: Double, _ N: Int) -> Double {
    let c1 = (b - a) / 2, c2 = (b + a) / 2
    var sum = 0.0
    for (root, weight) in legeRoots(N) {
        sum += weight * f(c1 * root + c2)
    }
    return c1 * sum
}

for n in 3...9 {
    print("\(n)   " + String(format: "%.10g", legeInte(exp, -3, 3, n)))
}
