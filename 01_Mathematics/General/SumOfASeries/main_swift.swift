// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func sumSeries(_ n: Int) -> Double {
    var ret: Double = 0
    
    for i in 1...n {
        ret += (1 / pow(Double(i), 2))
    }
    
    return ret
}

print(String(format: "%.14f", sumSeries(1000)))
