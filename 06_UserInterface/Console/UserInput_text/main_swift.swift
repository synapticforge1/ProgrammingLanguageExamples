// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

print("Enter a Number: ", terminator: "")
guard let nstr = readLine(), let num = Int(nstr.trimmingCharacters(in: .whitespaces)) else {
    print("Error: Please enter a valid integer for the number.")
    exit(0)
}
print("Enter a String: ", terminator: "")
let str = readLine() ?? ""
print("\n--- Results ---\nYour input:\n \(num) \(str)")
