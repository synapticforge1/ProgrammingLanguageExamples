// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (reduce, lazy and println are now methods or print) and printing the whole-number result without ".0". See ATTRIBUTION.md.
func dot(_ v1: [Double], _ v2: [Double]) -> Double {
  return zip(v1, v2).lazy.map(*).reduce(0, +)
}

print(Int(dot([1, 3, -5], [4, -2, -1])))
