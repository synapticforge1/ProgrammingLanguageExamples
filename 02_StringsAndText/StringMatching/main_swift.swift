// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func tf(_ b: Bool) -> String { return b ? "True" : "False" }

let s1 = "abracadabra"
let s2 = "abra"
print("\(s1) begins with \(s2): \(tf(s1.hasPrefix(s2)))")
print("\(s1) ends with \(s2): \(tf(s1.hasSuffix(s2)))")
if s1.contains(s2) {
    var indices: [String] = []
    var from = s1.startIndex
    while let r = s1.range(of: s2, range: from..<s1.endIndex) {
        indices.append(String(s1.distance(from: s1.startIndex, to: r.lowerBound)))
        from = s1.index(after: r.lowerBound)
    }
    print("\(s1) contains \(s2) at these indices: \(indices.joined(separator: ", "))")
} else {
    print("\(s1) does not contain \(s2).")
}
