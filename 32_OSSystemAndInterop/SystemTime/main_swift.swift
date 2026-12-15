// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
import Foundation

var now = Date()
FileHandle.standardError.write("\(now)\n".data(using: .utf8)!)
let year = Calendar.current.component(.year, from: now)
print("System time read: year >= 2025: \(year >= 2025)")
