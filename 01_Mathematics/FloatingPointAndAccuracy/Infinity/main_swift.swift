// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func getInf() -> Double {
   return Double.infinity
}

func show(_ x: Double) {
    print(x.isInfinite)
    print(x.isFinite)
    print("\(x < 0) \(x > 0)")
}

show(getInf())  // +infinity
show(-getInf()) // -infinity
