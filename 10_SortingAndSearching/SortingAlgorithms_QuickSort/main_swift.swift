// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 syntax (inout at the parameter type); the RC page omits partition(), so a Lomuto partition was added. See ATTRIBUTION.md.
func partition<T: Comparable>(_ elements: inout [T], _ range: Range<Int>) -> Int {
    let last = range.upperBound - 1
    elements.swapAt((range.lowerBound + last) / 2, last)
    var store = range.lowerBound
    for i in range.lowerBound ..< last {
        if elements[i] < elements[last] {
            elements.swapAt(i, store)
            store += 1
        }
    }
    elements.swapAt(store, last)
    return store
}

func quicksort<T: Comparable>(_ elements: inout [T], _ range: Range<Int>) {
  if (range.upperBound - range.lowerBound > 1) {
    let pivotIndex = partition(&elements, range)
    quicksort(&elements, range.lowerBound ..< pivotIndex)
    quicksort(&elements, pivotIndex+1 ..< range.upperBound)
  }
}

func quicksort<T: Comparable>(_ elements: inout [T]) {
  quicksort(&elements, elements.indices)
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(a.map(String.init).joined(separator: " "))
quicksort(&a)
print(a.map(String.init).joined(separator: " "))
