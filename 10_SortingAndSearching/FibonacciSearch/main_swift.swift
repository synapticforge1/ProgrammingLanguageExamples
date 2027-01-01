// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
func fibonacciSearch(_ lys: [Int], _ val: Int) -> Int? {
  var fibMMinus2 = 0
  var fibMMinus1 = 1
  var fibM = fibMMinus1 + fibMMinus2
  while fibM < lys.count {
    fibMMinus2 = fibMMinus1
    fibMMinus1 = fibM
    fibM = fibMMinus1 + fibMMinus2
  }
  var index = -1
  while fibM > 1 {
    let i = min(index + fibMMinus2, lys.count - 1)
    if lys[i] < val {
      fibM = fibMMinus1
      fibMMinus1 = fibMMinus2
      fibMMinus2 = fibM - fibMMinus1
      index = i
    } else if lys[i] > val {
      fibM = fibMMinus2
      fibMMinus1 = fibMMinus1 - fibMMinus2
      fibMMinus2 = fibM - fibMMinus1
    } else {
      return i
    }
  }
  if fibMMinus1 != 0 && index < lys.count - 1 && lys[index + 1] == val {
    return index + 1
  }
  return nil
}

func show(_ lys: [Int], _ val: Int) {
  if let index = fibonacciSearch(lys, val) {
    print("\(val): index \(index)")
  } else {
    print("\(val): not in the list")
  }
}

let numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
print(numbers)
for val in [6, 1, 11, 0, 12] { show(numbers, val) }

let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40] { show(primes, val) }
