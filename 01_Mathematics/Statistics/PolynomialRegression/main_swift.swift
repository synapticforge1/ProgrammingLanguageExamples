// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The original averages with integer division, which is right only when every sum is a multiple of the number of points
// (as it is here); average returns a Double instead, so other data works too.
import Foundation

let x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
let y = [1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321]

func average(_ input: [Int]) -> Double {
    return Double(input.reduce(0, +)) / Double(input.count)
}

func polyRegression(x: [Int], y: [Int]) {
    let xm = average(x)
    let ym = average(y)
    let x2m = average(x.map { $0 * $0 })
    let x3m = average(x.map { $0 * $0 * $0 })
    let x4m = average(x.map { $0 * $0 * $0 * $0 })
    let xym = average(zip(x, y).map { $0 * $1 })
    let x2ym = average(zip(x, y).map { $0 * $0 * $1 })

    let sxx = x2m - xm * xm
    let sxy = xym - xm * ym
    let sxx2 = x3m - xm * x2m
    let sx2x2 = x4m - x2m * x2m
    let sx2y = x2ym - x2m * ym

    let b = (sxy * sx2x2 - sx2y * sxx2) / (sxx * sx2x2 - sxx2 * sxx2)
    let c = (sx2y * sxx - sxy * sxx2) / (sxx * sx2x2 - sxx2 * sxx2)
    let a = ym - b * xm - c * x2m

    print(String(format: "Coefficients (High to Low): [%.1f, %.1f, %.1f]", c, b, a))
    print(String(format: "Equation: %.1fx^2 + %.1fx + %.1f", c, b, a))
}

polyRegression(x: x, y: y)
