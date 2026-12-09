// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (argument labels, no println/flatMap helper). See ATTRIBUTION.md.
// recursive version (RC code block 1)
func binarySearchRec<T: Comparable>(xs: [T], x: T) -> Int? {
  var recurse: ((Int, Int) -> Int?)!
  recurse = {(low, high) in switch (low + high) / 2 {
    case _ where high < low: return nil
    case let mid where xs[mid] > x: return recurse(low, mid - 1)
    case let mid where xs[mid] < x: return recurse(mid + 1, high)
    case let mid: return mid
  }}
  return recurse(0, xs.count - 1)
}

// iterative version (RC code block 2)
func binarySearch<T: Comparable>(xs: [T], x: T) -> Int? {
  var (low, high) = (0, xs.count - 1)
  while low <= high {
    switch (low + high) / 2 {
      case let mid where xs[mid] > x: high = mid - 1
      case let mid where xs[mid] < x: low = mid + 1
      case let mid: return mid
    }
  }
  return nil
}

func report(_ x: Int, _ r: Int?) {
  if let i = r { print("\(x) is at index \(i).") } else { print("\(x) is not found.") }
}

let a = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782]
report(2, binarySearch(xs: a, x: 2))
report(782, binarySearch(xs: a, x: 782))
report(5, binarySearchRec(xs: a, x: 5))
report(-31, binarySearchRec(xs: a, x: -31))
