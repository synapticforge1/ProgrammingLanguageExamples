// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func shuffle<T>(_ array: inout [T]) {
  for i in 1..<array.count {
    let j = Int.random(in: 0..<i)
    (array[i], array[j]) = (array[j], array[i])
  }
}

func issorted<T: Comparable>(_ ary: [T]) -> Bool {
  for i in 0..<(ary.count - 1) {
    if ary[i] > ary[i + 1] {
      return false
    }
  }
  return true
}

func bogosort<T: Comparable>(_ ary: inout [T]) {
  while !issorted(ary) {
    shuffle(&ary)
  }
}

var a = [4, 2, 5, 1, 3, 2]
print(a.map { String($0) }.joined(separator: " "))
bogosort(&a)
print(a.map { String($0) }.joined(separator: " "))
