// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its tuple return (print instead of the old println).
func addsub(x: Int, y: Int) -> (Int, Int) {
  return (x + y, x - y)
}

let (sum, difference) = addsub(x: 33, y: 12)
print("33 + 12 = \(sum)")
print("33 - 12 = \(difference)")
