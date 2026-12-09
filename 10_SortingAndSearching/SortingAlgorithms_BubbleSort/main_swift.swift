// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func bubbleSort<T: Comparable>(list: inout [T]) {
    var done = false
    while !done {
        done = true
        for i in 1..<list.count {
            if list[i - 1] > list[i] {
                (list[i], list[i - 1]) = (list[i - 1], list[i])
                done = false
            }
        }
    }
}

var list1 = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(list1.map(String.init).joined(separator: " "))
bubbleSort(list: &list1)
print(list1.map(String.init).joined(separator: " "))
