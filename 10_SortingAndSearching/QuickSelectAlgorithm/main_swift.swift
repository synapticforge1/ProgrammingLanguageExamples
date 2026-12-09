// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (no `var` parameters, no stdlib partition(_:_:), print/indices syntax changed). See ATTRIBUTION.md.

// The RC code relied on an old stdlib partition(&elements, range); supply an equivalent (Lomuto, last element as pivot).
func partition<T: Comparable>(_ elements: inout [T], _ r: Range<Int>) -> Int {
  let last = r.upperBound - 1
  let pivot = elements[last]
  var store = r.lowerBound
  for i in r.lowerBound..<last where elements[i] < pivot {
    elements.swapAt(i, store)
    store += 1
  }
  elements.swapAt(store, last)
  return store
}

func select<T: Comparable>(_ input: [T], _ n: Int) -> T {
  var elements = input
  var r = elements.indices
  while true {
    let pivotIndex = partition(&elements, r)
    if n == pivotIndex {
      return elements[pivotIndex]
    } else if n < pivotIndex {
      r = r.lowerBound..<pivotIndex
    } else {
      r = (pivotIndex + 1)..<r.upperBound
    }
  }
}

print("[", terminator: "")
for i in 0 ..< 10 {
  let a = [9, 8, 7, 6, 5, 0, 1, 2, 3, 4]
  print(select(a, i), terminator: "")
  if i < 9 { print(", ", terminator: "") }
}
print("]")
