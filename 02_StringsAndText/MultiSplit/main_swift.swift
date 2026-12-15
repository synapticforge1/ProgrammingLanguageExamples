// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
extension String {
  func multiSplit(on seps: [String]) -> [String] {
    var matches = [String]()
    var i = startIndex
    var lastMatch = startIndex

    main: while i != endIndex {
      for (j, sep) in seps.enumerated() where self[i...].hasPrefix(sep) {
        if i > lastMatch {
          matches.append("'\(self[lastMatch..<i])'")
        }
        matches.append("(\(j), \(distance(from: startIndex, to: i)))")

        lastMatch = index(i, offsetBy: sep.count)
        i = lastMatch

        continue main
      }

      i = index(i, offsetBy: 1)
    }

    if i > lastMatch {
      matches.append("'\(self[lastMatch..<i])'")
    }

    return matches
  }
}

print("[" + "a!===b=!=c".multiSplit(on: ["==", "!=", "="]).joined(separator: ", ") + "]")
print("[" + "a!===b=!=c".multiSplit(on: ["!=", "==", "="]).joined(separator: ", ") + "]")
