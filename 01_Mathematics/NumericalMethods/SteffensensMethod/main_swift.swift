// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_java.java (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func aitken(_ f: (Double) -> Double, _ p0: Double) -> Double {
    let p1 = f(p0)
    let p2 = f(p1)
    let p1m0 = p1 - p0
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0)
}

func steffensenAitken(_ f: (Double) -> Double, _ pinit: Double, tol: Double, maxiter: Int) -> Double? {
    var p0 = pinit
    var p = aitken(f, p0)
    var iter = 1
    while abs(p - p0) > tol && iter < maxiter {
        p0 = p
        p = aitken(f, p0)
        iter += 1
    }
    // written this way round, a NaN is no answer too
    return abs(p - p0) <= tol ? p : nil
}

func deCasteljau(_ c0: Double, _ c1: Double, _ c2: Double, _ t: Double) -> Double {
    let s = 1.0 - t
    let c01 = s * c0 + t * c1
    let c12 = s * c1 + t * c2
    return s * c01 + t * c12
}

func xConvexLeftParabola(_ t: Double) -> Double { deCasteljau(2.0, -8.0, 2.0, t) }

func yConvexRightParabola(_ t: Double) -> Double { deCasteljau(1.0, 2.0, 3.0, t) }

func implicitEquation(_ x: Double, _ y: Double) -> Double { 5.0 * x * x + y - 5.0 }

func f(_ t: Double) -> Double {
    implicitEquation(xConvexLeftParabola(t), yConvexRightParabola(t)) + t
}

var t0 = 0.0
for _ in 0..<11 {
    print(String(format: "t0 = %.1f : ", t0), terminator: "")
    if let t = steffensenAitken(f, t0, tol: 0.00000001, maxiter: 1000) {
        let x = xConvexLeftParabola(t)
        let y = yConvexRightParabola(t)
        if abs(implicitEquation(x, y)) <= 0.000001 {
            print(String(format: "intersection at (%.10f, %.10f)", x, y))
        } else {
            print("spurious solution")
        }
    } else {
        print("no answer")
    }
    t0 += 0.1
}
