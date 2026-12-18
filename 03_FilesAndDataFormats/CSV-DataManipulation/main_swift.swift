// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_swift/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
import Foundation

let fm = FileManager.default
let work = "work_swift"

// Windows can briefly hold a deleted file, so removal retries.
func removeWork() throws {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: work)
        if !fm.fileExists(atPath: work) { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
    try fm.removeItem(atPath: work)
}

// sum of a row of integers, or "NA" when a cell is not a number
func sumRow(_ row: [String]) -> String {
    var total = 0
    for x in row {
        guard let n = Int(x) else { return "NA" }
        total += n
    }
    return String(total)
}

try removeWork()
try fm.createDirectory(atPath: work, withIntermediateDirectories: true)
try fm.copyItem(atPath: "rsc/data.csv", toPath: work + "/data.csv")

let text = try String(contentsOfFile: work + "/data.csv", encoding: .utf8)
var rows = text.split(whereSeparator: \.isNewline).map { $0.split(separator: ",", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) } }
rows[0].append("SUM")
for i in 1..<rows.count {
    rows[i].append(sumRow(rows[i]))
}
let revised = rows.map { $0.joined(separator: ",") + "\n" }.joined()
try revised.write(toFile: work + "/data_revised.csv", atomically: true, encoding: .utf8)

print(try String(contentsOfFile: work + "/data_revised.csv", encoding: .utf8), terminator: "")
try removeWork()
