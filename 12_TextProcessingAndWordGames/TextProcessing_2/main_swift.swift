// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func fmt2(_ x: Double) -> String {
    let r = Int((x * 100).rounded())
    let f = r % 100
    return "\(r / 100)." + (f < 10 ? "0" : "") + "\(f)"
}

guard let data = FileManager.default.contents(atPath: "rsc/readings.txt"),
      let text = String(data: data, encoding: .utf8) else {
    print("cannot open rsc/readings.txt")
    exit(1)
}

var count = 0
var invalid = 0
var allGood = 0
var dateMap: [String: Int] = [:]
var order: [String] = [] // dates in first-seen order

for line in text.split(separator: "\n", omittingEmptySubsequences: false).dropLast(text.hasSuffix("\n") ? 1 : 0) {
    count += 1
    let fields = line.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" }).map(String.init)
    if fields.count == 49 {
        let date = fields[0]
        if dateMap[date] == nil { order.append(date) }
        dateMap[date, default: 0] += 1
        var good = 0
        for i in stride(from: 2, to: fields.count, by: 2) {
            if (Int(fields[i]) ?? 0) >= 1 { good += 1 }
        }
        if good == 24 { allGood += 1 }
    } else {
        invalid += 1
    }
}

print("File = rsc/readings.txt")
print("\nDuplicated dates:")
for d in order where dateMap[d]! > 1 {
    print("  \(d) (\(dateMap[d]!) times)")
}
print("\nTotal number of records   : \(count)")
print("Number of invalid records : \(invalid) (\(fmt2(Double(invalid) / Double(count) * 100.0))%)")
print("Number which are all good : \(allGood) (\(fmt2(Double(allGood) / Double(count) * 100.0))%)")
