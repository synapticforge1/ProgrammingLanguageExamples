// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift and the shared test data. See ATTRIBUTION.md.
import Foundation

let str = "This is a string"

if str.range(of: "string$", options: .regularExpression) != nil {
    print("Ends with string.")
}

let result = str.replacingOccurrences(of: " a ", with: " another ", options: .regularExpression)
print(result)
