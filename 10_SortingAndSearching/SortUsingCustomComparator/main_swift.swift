// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (sort(by:), count, lowercased()) and ascending case-insensitive order for equal lengths (the RC page compares with > which sorts them descending). See ATTRIBUTION.md.
import Foundation

var list = ["Here", "are", "some", "sample", "strings", "to", "be", "sorted"]

list.sort {lhs, rhs in
  let lhsCount = lhs.count
  let rhsCount = rhs.count
  let result = rhsCount - lhsCount

  if result == 0 {
    return lhs.lowercased() < rhs.lowercased()
  }

  return lhsCount > rhsCount
}
print(list.joined(separator: " "))
