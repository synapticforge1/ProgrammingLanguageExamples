// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (Foundation and standard library API renames). See ATTRIBUTION.md.
import Foundation

guard
    let input = try? String(contentsOfFile: "rsc/unixdict.txt", encoding: .utf8)
    else { exit(EXIT_FAILURE) }

let words = input.components(separatedBy: CharacterSet.newlines)
let group: ([Int: [String]], String) -> [Int: [String]] = {
    var d = $0; let g = d[$1.count] ?? []
    d[$1.count] = g + [$1]
    return d
}
let ordered: ([String], String) -> [String] = {
    guard String($1.sorted()) == $1 else { return $0 }
    return $0 + [$1]
}

let groups = words
    .reduce([String](), ordered)
    .reduce([Int: [String]](), group)

guard
    let maxLength = groups.keys.max(),
    let maxLengthGroup = groups[maxLength]
    else { exit(EXIT_FAILURE) }

maxLengthGroup.forEach { print($0) }
