// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (no C-style for loop). See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
import Foundation

func rk4(dx: Double, x: Double, y: Double, f: (Double, Double) -> Double) -> Double {
    let k1 = dx * f(x, y)
    let k2 = dx * f(x + dx / 2, y + k1 / 2)
    let k3 = dx * f(x + dx / 2, y + k2 / 2)
    let k4 = dx * f(x + dx, y + k3)

    return y + (k1 + 2 * k2 + 2 * k3 + k4) / 6
}

var y = [Double]()
var x: Double = 0.0
var y2: Double = 0.0

let x0: Double = 0.0
let x1: Double = 10.0
let dx: Double = 0.1

let n = Int(1 + (x1 - x0) / dx)

y.append(1)
for i in 1..<n {
    y.append(rk4(dx: dx, x: x0 + dx * (Double(i) - 1), y: y[i - 1]) { (x: Double, y: Double) -> Double in
        return x * sqrt(y)
    })
}

for i in stride(from: 0, to: n, by: 10) {
    x = x0 + dx * Double(i)
    y2 = pow(x * x / 4 + 1, 2)

    print(String(format: "y(%4.1f) =%10.5f (relative error:%+12.4e)", x, y[i], y[i] - y2))
}
