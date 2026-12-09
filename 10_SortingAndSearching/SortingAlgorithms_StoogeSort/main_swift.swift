// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func stoogeSort(_ arr: inout [Int], _ i: Int = 0, _ jj: Int = -1) {
    var j = jj
    if j == -1 {
        j = arr.count - 1
    }
    
    if arr[i] > arr[j] {
        arr.swapAt(i, j)
    }
    
    if j - i > 1 {
        let t = (j - i + 1) / 3
        stoogeSort(&arr, i, j - t)
        stoogeSort(&arr, i + t, j)
        stoogeSort(&arr, i, j - t)
    }
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]

print(a.map(String.init).joined(separator: " "))
stoogeSort(&a)
print(a.map(String.init).joined(separator: " "))
