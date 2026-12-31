// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func ackerman(m: Int, n: Int) -> Int {
    if m == 0 {
        return n+1
    } else if n == 0 {
        return ackerman(m: m-1, n: 1)
    } else {
        return ackerman(m: m-1, n: ackerman(m: m, n: n-1))
    }
}

for m in 0...4 {
    for n in 0..<(5 - m) {
        print("A(\(m), \(n)) = \(ackerman(m: m, n: n))")
    }
}
