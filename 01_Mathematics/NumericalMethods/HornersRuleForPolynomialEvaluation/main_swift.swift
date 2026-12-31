// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (reduce, reversed and print). See ATTRIBUTION.md.
import Foundation

func horner(coefs: [Double], x: Double) -> Double {
  return coefs.lazy.reversed().reduce(0) { $0 * x + $1 }
}

print(String(format: "%.0f", horner(coefs: [-19, 7, -4, 6], x: 3)))
