// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), rewritten for current Swift (inout at the call site, no j--, Swift.swap). See ATTRIBUTION.md.
func insertionSort<T: Comparable>(_ list: inout [T]) {
    for i in 1..<list.count {
        var j = i

        while j > 0 && list[j - 1] > list[j] {
            list.swapAt(j, j - 1)
            j -= 1
        }
    }
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(a.map { String($0) }.joined(separator: " "))
insertionSort(&a)
print(a.map { String($0) }.joined(separator: " "))
