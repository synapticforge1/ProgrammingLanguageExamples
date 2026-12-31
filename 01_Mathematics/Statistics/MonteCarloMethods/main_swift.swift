// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
import Foundation

let M: Int64 = 2147483647
var state: Int64 = 1

func coordinate() -> Int64 {
    state = state * 48271 % M
    return 2 * state - M
}

func mcpi(sampleSize size:Int) -> Double {
    var m = 0 as Double
    
    for _ in 0..<size {
        let x = coordinate()
        let y = coordinate()
        
        if ((x * x) + (y * y) < M * M) {
            m += 1
        }
    }
    
    return (4.0 * m) / Double(size)
}

print(String(format: "%.7f", mcpi(sampleSize: 1000)))
print(String(format: "%.7f", mcpi(sampleSize: 1000000)))
print(String(format: "%.7f", mcpi(sampleSize: 10000000)))
