// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
import Foundation

let end = 10.0

func slope(_ t: Double, _ y: Double) -> Double { t * y.squareRoot() }

// The textbook form: works for any slope function and keeps every point.
func general(_ f: (Double, Double) -> Double, steps: Int) -> Double {
    let h = end / Double(steps)
    var ys = [1.0]
    ys.reserveCapacity(steps + 1)
    for i in 0..<steps {
        let t = Double(i) * h, y = ys[i]
        let k1 = h * f(t, y)
        let k2 = h * f(t + h / 2, y + k1 / 2)
        let k3 = h * f(t + h / 2, y + k2 / 2)
        let k4 = h * f(t + h, y + k3)
        ys.append(y + (k1 + 2 * k2 + 2 * k3 + k4) / 6)
    }
    return ys[steps]
}

// The same method with the slope written into the loop, and only the last point kept.
func writtenOut(_ start: Double, steps: Int) -> Double {
    let h = end / Double(steps), half = h / 2, sixth = h / 6
    var y = start
    for i in 0..<steps {
        let t = Double(i) * h, mid = t + half
        let a = t * y.squareRoot()
        let b = mid * (y + half * a).squareRoot()
        let c = mid * (y + half * b).squareRoot()
        let d = (t + h) * (y + h * c).squareRoot()
        y += sixth * (a + 2 * (b + c) + d)
    }
    return y
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
func extrapolation(_ f: (Double, Double) -> Double, steps: Int) -> Double {
    let h = end / Double(steps)
    var y = 1.0
    var table = [Double](repeating: 0, count: 7)
    for i in 0..<steps {
        let t = Double(i) * h, first = f(t, y)
        for k in table.indices {
            let parts = 2 * (k + 1)
            let part = h / Double(parts)
            var before = y, now = y + part * first
            for s in 1..<parts {
                (before, now) = (now, before + 2 * part * f(t + Double(s) * part, now))
            }
            table[k] = (before + now + part * f(t + h, now)) / 2
            for j in (0..<k).reversed() {
                let ratio = Double(parts) / Double(2 * (j + 1))
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1)
            }
        }
        y = table[0]
    }
    return y
}

// Finishes one start value before it begins the next.
func oneByOne(_ ys: inout [Double], steps: Int) {
    for i in ys.indices { ys[i] = writtenOut(ys[i], steps: steps) }
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
func sideBySide(_ ys: inout [Double], steps: Int) {
    let h = end / Double(steps), half = h / 2, sixth = h / 6
    for step in 0..<steps {
        let t = Double(step) * h, mid = t + half, last = t + h
        for i in ys.indices {
            let y = ys[i]
            let a = t * y.squareRoot()
            let b = mid * (y + half * a).squareRoot()
            let c = mid * (y + half * b).squareRoot()
            let d = last * (y + h * c).squareRoot()
            ys[i] = y + sixth * (a + 2 * (b + c) + d)
        }
    }
}

func printTime(_ title: String, _ elapsed: Duration) {
    let ms = String(format: "%.3f", elapsed / .milliseconds(1))
    FileHandle.standardError.write(Data("\(title): \(ms) ms\n".utf8))
}

func reportOne(_ name: String, steps: Int, _ solve: (Int) -> Double) {
    var y = 0.0
    let elapsed = ContinuousClock().measure { y = solve(steps) }
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    let units = Int((y - 676) * 0x1p43)
    let title = "One start value, \(name), \(steps) steps"
    print("\(title): y(10) = \(String(format: "%.6f", y)), off by \(units) units in the last place")
    printTime(title, elapsed)
}

func reportMany(_ name: String, steps: Int, _ solve: (inout [Double], Int) -> Void) {
    var ys = (0..<1000).map { 1 + Double($0) / 100 }
    let elapsed = ContinuousClock().measure { solve(&ys, steps) }
    let total = ys.reduce(0, +)
    let title = "\(ys.count) start values, \(name), \(steps) steps"
    print("\(title): sum of y(10) = \(String(format: "%.6f", total))")
    printTime(title, elapsed)
}

reportOne("general", steps: 1_000_000) { general(slope, steps: $0) }
reportOne("written out", steps: 1_000_000) { writtenOut(1, steps: $0) }
reportOne("extrapolation", steps: 10) { extrapolation(slope, steps: $0) }
reportMany("one by one", steps: 1000) { oneByOne(&$0, steps: $1) }
reportMany("side by side", steps: 1000) { sideBySide(&$0, steps: $1) }
