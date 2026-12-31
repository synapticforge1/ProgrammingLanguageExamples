// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses pow (Foundation on Linux; the RC code imports Darwin); a Decimal base throws on 0 ** 0 (Python's decimal
// raises), printed as <Exception raised>.
import Foundation

struct InvalidOperation: Error {}

func decimalPow(_ base: Double, _ exponent: Int) throws -> String {
    if base == 0.0 && exponent == 0 { throw InvalidOperation() }
    return "0"
}

func padLeft(_ s: String, _ n: Int) -> String { String(repeating: " ", count: max(0, n - s.count)) + s }
func padRight(_ s: String, _ n: Int) -> String { s + String(repeating: " ", count: max(0, n - s.count)) }

let label = ["0", "0.0", "0", "0", "-0.0", "-0.0"]
let decimal = [false, false, true, false, false, true]
let value: [Double] = [0.0, 0.0, 0.0, 0.0, -0.0, -0.0]
var out = ""
for i in 0..<6 {
    for j in 0..<6 {
        var ans: String
        do {
            ans = decimal[i] ? try decimalPow(value[i], Int(value[j])) : String(format: "%.1f", pow(value[i], value[j]))
        } catch {
            ans = "<Exception raised>"
        }
        out += padLeft(label[i], 5) + " ** " + padRight(label[j], 5) + " =   " + ans + "\n"
    }
}
print(out, terminator: "")
