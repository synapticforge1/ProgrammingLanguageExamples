// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (plain file reading, no dates). See ATTRIBUTION.md.
import Foundation

let fmtDbl = { (x: Double, w: Int) in String(format: "%\(w).3f", x) }

guard let content = try? String(contentsOfFile: "rsc/readings.txt", encoding: .utf8) else {
  print("Can't open rsc/readings.txt")
  exit(1)
}

var invalidPeriods = 0
var sumFile = 0.0
var readings = 0
var longestInvalid = -1
var longestInvalidEnd = ""
var date = ""

for line in content.split(separator: "\n") {
  let lineSplit = line.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" }).map(String.init)

  guard !lineSplit.isEmpty else { continue }
  date = lineSplit[0]

  if lineSplit.count != 49 {
    print("Line:  \(date) does not have 49 fields and has been ignored")
    continue
  }

  let data = Array(lineSplit.dropFirst())
  let parsed = stride(from: 0, to: data.endIndex, by: 2).map({ idx -> (Double, Int) in
    return (Double(data[idx]) ?? 0, Int(data[idx + 1]) ?? 0)
  })

  var sum = 0.0
  var numValid = 0

  for (val, flag) in parsed {
    if flag <= 0 {
      invalidPeriods += 1
    } else {
      if invalidPeriods > longestInvalid {
        longestInvalid = invalidPeriods
        longestInvalidEnd = date
      }

      sum += val
      numValid += 1
      invalidPeriods = 0
    }
  }

  sumFile += sum
  readings += numValid
  let avg = numValid > 0 ? sum / Double(numValid) : 0.0
  print("Line:  \(date)  Reject: \(String(format: "%2d", parsed.count - numValid))  Accept: \(String(format: "%2d", numValid))  Line_tot: \(fmtDbl(sum, 7))  Line_avg: \(fmtDbl(avg, 7))")
}

if invalidPeriods > longestInvalid {
  longestInvalid = invalidPeriods
  longestInvalidEnd = date
}

let average = readings > 0 ? sumFile / Double(readings) : 0.0
print("")
print("File     = readings.txt")
print("Total    = \(fmtDbl(sumFile, 7))")
print("Readings = \(readings)")
print("Average  = \(fmtDbl(average, -7))")
print("")
print("Maximum run of \(longestInvalid) consecutive false readings")
print("ends at line starting with date: \(longestInvalidEnd)")
