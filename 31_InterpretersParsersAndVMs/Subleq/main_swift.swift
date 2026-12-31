// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
import Foundation

func subleq(_ inst: inout [Int]) {
  var i = 0
  
  while i >= 0 {
    if inst[i] == -1 {
      inst[inst[i + 1]] = Int(readLine(strippingNewline: true)!.unicodeScalars.first!.value)
    } else if inst[i + 1] == -1 {
      print(String(UnicodeScalar(inst[inst[i]])!), terminator: "")
    } else {
      inst[inst[i + 1]] -= inst[inst[i]]
      
      if inst[inst[i + 1]] <= 0 {
        i = inst[i + 2]
        continue
      }
    }
    
    i += 3
  }
}

// rsc/subleqCode.txt: the number of words, then the words
let text = try! String(contentsOfFile: "rsc/subleqCode.txt", encoding: .utf8)
var prog = text.split(whereSeparator: { $0.isWhitespace }).dropFirst().map { Int($0)! }

subleq(&prog)
