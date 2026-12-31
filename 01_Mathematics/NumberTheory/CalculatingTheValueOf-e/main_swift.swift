// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and M_E, each rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
import Foundation


func calculateE(epsilon: Double = 1.0e-15) -> Double {
  var fact: UInt64 = 1
  var e = 2.0, e0 = 0.0
  var n = 2

  repeat {
    e0 = e
    fact *= UInt64(n)
    n += 1
    e += 1.0 / Double(fact)
  } while fabs(e - e0) >= epsilon

  return e
}

print(String(format: "Computed e = %.14g", calculateE()))
print(String(format: "Real e = %.14g", M_E))
