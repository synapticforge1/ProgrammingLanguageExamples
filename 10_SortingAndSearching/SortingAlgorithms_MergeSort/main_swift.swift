// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), rewritten for the shared test data and output (the algorithm is unchanged). See ATTRIBUTION.md.
import Foundation

func mergeSort(_ array: [Int]) -> [Int] {
  guard array.count > 1 else { return array }

  let middleIndex = array.count / 2

  let leftPart = mergeSort(Array(array[0..<middleIndex]))
  let rightPart = mergeSort(Array(array[middleIndex..<array.count]))

  func merge(left: [Int], right: [Int]) -> [Int] {
    var leftIndex = 0
    var rightIndex = 0
  
    var merged = [Int]()
    merged.reserveCapacity(left.count + right.count)
  
    while leftIndex < left.count && rightIndex < right.count {
      if left[leftIndex] < right[rightIndex] {
        merged.append(left[leftIndex])
        leftIndex += 1
      } else if left[leftIndex] > right[rightIndex] {
        merged.append(right[rightIndex])
        rightIndex += 1
      } else {
        merged.append(left[leftIndex])
        leftIndex += 1
        merged.append(right[rightIndex])
        rightIndex += 1
      }
    }
  
    while leftIndex < left.count {
      merged.append(left[leftIndex])
      leftIndex += 1
    }
  
    while rightIndex < right.count {
      merged.append(right[rightIndex])
      rightIndex += 1
    }
  
    return merged
  }

  return merge(left: leftPart, right: rightPart)
}

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(a.map { String($0) }.joined(separator: " "))
print(mergeSort(a).map { String($0) }.joined(separator: " "))
