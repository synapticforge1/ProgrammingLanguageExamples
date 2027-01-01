// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import Foundation

var now = Date()
var utc = Calendar(identifier: .gregorian)
utc.timeZone = TimeZone(identifier: "UTC")!
let formatter = DateFormatter()
formatter.locale = Locale(identifier: "en_US_POSIX")
formatter.timeZone = utc.timeZone
formatter.dateFormat = "yyyy-MM-dd HH:mm:ss 'UTC'"
FileHandle.standardError.write("\(formatter.string(from: now))\n".data(using: .utf8)!)
let year = utc.component(.year, from: now)
print("System time read: year >= 2025: \(year >= 2025)")
