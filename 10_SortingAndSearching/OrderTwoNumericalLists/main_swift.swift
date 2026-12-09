// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (lexicographicalCompare is now lexicographicallyPrecedes, println is print). See ATTRIBUTION.md.
let lists: [[Int]] = [
    [1, 2, 3, 4, 5], [1, 2, 1, 5, 2, 2], [1, 2, 1, 5, 2], [1, 2, 1, 5, 2],
    [1, 2, 1, 3, 2], [1, 2, 0, 4, 4, 0, 0, 0], [1, 2, 0, 4, 4, 1, 0, 0],
]
for (i, l) in lists.enumerated() {
    print("list\(i + 1) : [\(l.map(String.init).joined(separator: ", "))]")
}
print("")
for i in 0..<(lists.count - 1) {
    // a > b  <=>  b "less than" a
    let gt = lists[i + 1].lexicographicallyPrecedes(lists[i])
    print("list\(i + 1) > list\(i + 2) = \(gt ? "True" : "False")")
}
