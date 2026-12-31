// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out.
import Foundation

let numberFormat = "%6.3f %6.3f"
let k = 0.07
let initialTemp = 100.0
let finalTemp = 20.0
let startTime = 0
let endTime = 100

func ivpEuler(function: (Double, Double) -> Double, initialValue: Double, step: Int) {
    var y = initialValue
    for t in stride(from: startTime, through: endTime, by: step) {
        print(String(format: numberFormat, Double(t), y))
        y += Double(step) * function(Double(t), y)
    }
}

func cooling(t: Double, temp: Double) -> Double {
    return -k * (temp - finalTemp)
}

ivpEuler(function: cooling, initialValue: initialTemp, step: 10)
