// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 syntax (inout parameter, enumerated(), no C-style var patterns). See ATTRIBUTION.md.
func shellsort<T: Comparable>(_ seq: inout [T]) {
    var inc = seq.count / 2
    while inc > 0 {
        for (start, el) in seq.enumerated() {
            var i = start
            while i >= inc && seq[i - inc] > el {
                seq[i] = seq[i - inc]
                i -= inc
            }
            seq[i] = el
        }
        if inc == 2 {
            inc = 1
        } else {
            inc = inc * 5 / 11
        }
    }
}

var data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(data.map(String.init).joined(separator: " "))
shellsort(&data)
print(data.map(String.init).joined(separator: " "))
