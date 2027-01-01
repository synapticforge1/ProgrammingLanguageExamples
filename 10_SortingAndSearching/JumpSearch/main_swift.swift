// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.

func jumpSearch(_ a: [Int], _ val: Int) -> Int? {
    let length = a.count
    let jump = Int(Double(length).squareRoot())
    var left = 0
    var right = 0
    while left < length && a[left] <= val {
        right = min(length - 1, left + jump)
        if a[left] <= val && a[right] >= val { break }
        left += jump
    }
    if left >= length || a[left] > val { return nil }
    right = min(length - 1, right)
    var i = left
    while i <= right && a[i] <= val {
        if a[i] == val { return i }
        i += 1
    }
    return nil
}

func show(_ a: [Int], _ val: Int) {
    if let index = jumpSearch(a, val) {
        print("\(val): index \(index)")
    } else {
        print("\(val): not in the list")
    }
}

let numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9]
print(numbers)
for val in [5, 1, 9, 0, 10] { show(numbers, val) }

let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40] { show(primes, val) }
