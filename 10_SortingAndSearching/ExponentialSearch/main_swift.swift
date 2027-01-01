// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
// A prefix slice of an array keeps the array's indices, which start at 0, so the result needs no offset.
func binarySearch(_ lys: ArraySlice<Int>, _ val: Int) -> Int? {
  var first = 0
  var last = lys.count - 1
  var index: Int? = nil
  while first <= last && index == nil {
    let mid = (first + last) / 2
    if lys[mid] == val {
      index = mid
    } else if val < lys[mid] {
      last = mid - 1
    } else {
      first = mid + 1
    }
  }
  return index
}

func exponentialSearch(_ lys: [Int], _ val: Int) -> Int? {
  if lys[0] == val { return 0 }
  var index = 1
  while index < lys.count && lys[index] <= val {
    index *= 2
  }
  return binarySearch(lys[..<min(index, lys.count)], val)
}

func show(_ lys: [Int], _ val: Int) {
  if let index = exponentialSearch(lys, val) {
    print("\(val): index \(index)")
  } else {
    print("\(val): not in the list")
  }
}

let numbers = [1, 2, 3, 4, 5, 6, 7, 8]
print(numbers)
for val in [3, 1, 8, 0, 9] { show(numbers, val) }

let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40] { show(primes, val) }
