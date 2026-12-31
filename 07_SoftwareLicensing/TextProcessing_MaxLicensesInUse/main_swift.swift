// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

var out = 0, maxOut = -1
var maxTimes: [String] = []
let text = try! String(contentsOfFile: "rsc/mlijobs.txt", encoding: .utf8)
for job in text.split(separator: "\n") {
    out += job.contains("OUT") ? 1 : -1
    if out > maxOut {
        maxOut = out
        maxTimes = []
    }
    if out == maxOut {
        maxTimes.append(String(job.split(separator: " ")[3]))
    }
}
print("Maximum simultaneous license use is \(maxOut) at the following times:")
print("  " + maxTimes.joined(separator: "\n  "))
