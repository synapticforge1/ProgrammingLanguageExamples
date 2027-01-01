// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

func interpolationSearch(_ a: [Int], _ val: Int) -> Int? {
    var low = 0
    var high = a.count - 1
    while low <= high && val >= a[low] && val <= a[high] {
        if a[low] == a[high] { return low }  // val lies between two equal numbers, so it is that number
        let index = low + Int(Double(high - low) / Double(a[high] - a[low]) * Double(val - a[low]))
        if a[index] == val { return index }
        if a[index] < val {
            low = index + 1
        } else {
            high = index - 1
        }
    }
    return nil
}

func show(_ a: [Int], _ val: Int) {
    if let index = interpolationSearch(a, val) {
        print("\(val): index \(index)")
    } else {
        print("\(val): not in the list")
    }
}

let numbers = [1, 2, 3, 4, 5, 6, 7, 8]
print(numbers)
for val in [6, 1, 8, 0, 9] { show(numbers, val) }

let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40] { show(primes, val) }

let single = [4]
print(single)
show(single, 4)
