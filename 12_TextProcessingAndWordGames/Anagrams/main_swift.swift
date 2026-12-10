// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

let wordsstring = try String(contentsOfFile: "rsc/unixdict.txt", encoding: .utf8)
let words = wordsstring.components(separatedBy: "\n").filter { !$0.isEmpty }

extension String {
    var charactersAscending : String {
        return String(Array(self).sorted())
    }
}

var charsToWords = [String:[String]]()
var order = [String]()   // keys in first-seen order, so the output is deterministic
var biggest = 0

for thisword in words {
    let chars = thisword.charactersAscending

    if charsToWords[chars] == nil {
        charsToWords[chars] = []
        order.append(chars)
    }
    charsToWords[chars]!.append(thisword)
    biggest = max(biggest, charsToWords[chars]!.count)
}

for key in order {
    let group = charsToWords[key]!
    if group.count == biggest {
        print("[" + group.map { "'\($0)'" }.joined(separator: ", ") + "]")
    }
}
