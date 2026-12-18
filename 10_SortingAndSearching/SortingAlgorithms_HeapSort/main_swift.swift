// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), rewritten for Swift 6 (the RC code uses removed syntax: inout label position, argument labels, start--). See ATTRIBUTION.md.
func heapsort<T: Comparable>(_ list: inout [T]) {
    let count = list.count

    func shiftDown(_ list: inout [T], _ start: Int, _ end: Int) {
        var root = start

        while root * 2 + 1 <= end {
            let child = root * 2 + 1
            var swap = root

            if list[swap] < list[child] {
                swap = child
            }

            if child + 1 <= end && list[swap] < list[child + 1] {
                swap = child + 1
            }

            if swap == root {
                return
            } else {
                (list[root], list[swap]) = (list[swap], list[root])
                root = swap
            }
        }
    }

    func heapify(_ list: inout [T], _ count: Int) {
        var start = (count - 2) / 2

        while start >= 0 {
            shiftDown(&list, start, count - 1)

            start -= 1
        }
    }

    heapify(&list, count)

    var end = count - 1

    while end > 0 {
        (list[end], list[0]) = (list[0], list[end])

        end -= 1

        shiftDown(&list, 0, end)
    }
}

var array = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(array.map { String($0) }.joined(separator: " "))
heapsort(&array)
print(array.map { String($0) }.joined(separator: " "))
