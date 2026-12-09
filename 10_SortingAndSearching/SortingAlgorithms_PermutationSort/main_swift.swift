// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func in_order(_ a: [Int], _ n: Int) -> Bool {
    var i = 1
    while i < n {
        if a[i - 1] > a[i] {
            return false
        }
        i = i + 1
    }
    return true
}

func next_permutation(_ a: inout [Int], _ n: Int) {
    var i = n - 2
    while (i >= 0) && (a[i] >= a[i + 1]) {
        i = i - 1
    }
    if i < 0 {
        var lo = 0
        var hi = n - 1
        while lo < hi {
            a.swapAt(lo, hi)
            lo = lo + 1
            hi = hi - 1
        }
        return
    }
    var j = n - 1
    while a[j] <= a[i] {
        j = j - 1
    }
    a.swapAt(i, j)
    var lo2 = i + 1
    var hi2 = n - 1
    while lo2 < hi2 {
        a.swapAt(lo2, hi2)
        lo2 = lo2 + 1
        hi2 = hi2 - 1
    }
}

func permutation_sort(_ a: inout [Int], _ n: Int) {
    while !in_order(a, n) {
        next_permutation(&a, n)
    }
}

func show(_ a: [Int]) {
    print(a.map { String($0) }.joined(separator: " "))
}

var a = [4, 65, 2, -31, 0, 99, 2, 83]
let n = a.count
show(a)
permutation_sort(&a, n)
show(a)
