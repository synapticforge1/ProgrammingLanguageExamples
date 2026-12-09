// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func combSort(_ list: inout [Int]) {
    var swapped = true
    var gap = list.count

    while gap > 1 || swapped {
        gap = gap * 10 / 13

        if gap == 9 || gap == 10 {
            gap = 11
        } else if gap < 1 {
            gap = 1
        }

        swapped = false

        var i = 0
        var j = gap
        while j < list.count {
            if list[i] > list[j] {
                (list[i], list[j]) = (list[j], list[i])
                swapped = true
            }
            i += 1
            j += 1
        }
    }
}

func sortArray(_ a: inout [Int]) {
    combSort(&a)
}

func show(_ a: [Int]) {
    print(a.map { String($0) }.joined(separator: " "))
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
show(a)
sortArray(&a)
show(a)
