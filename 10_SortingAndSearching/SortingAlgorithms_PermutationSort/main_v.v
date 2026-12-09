// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn in_order(a []int, n int) bool {
    mut i := 1
    for i < n {
        if a[i - 1] > a[i] {
            return false
        }
        i = i + 1
    }
    return true
}

fn next_permutation(mut a []int, n int) {
    mut i := n - 2
    for (i >= 0) && (a[i] >= a[i + 1]) {
        i = i - 1
    }
    if i < 0 {
        mut lo := 0
        mut hi := n - 1
        for lo < hi {
            a[lo], a[hi] = a[hi], a[lo]
            lo = lo + 1
            hi = hi - 1
        }
        return
    }
    mut j := n - 1
    for a[j] <= a[i] {
        j = j - 1
    }
    a[i], a[j] = a[j], a[i]
    mut lo2 := i + 1
    mut hi2 := n - 1
    for lo2 < hi2 {
        a[lo2], a[hi2] = a[hi2], a[lo2]
        lo2 = lo2 + 1
        hi2 = hi2 - 1
    }
}

fn permutation_sort(mut a []int, n int) {
    for !in_order(a, n) {
        next_permutation(mut a, n)
    }
}

fn main() {
    mut a := [4, 65, 2, -31, 0, 99, 2, 83]
    n := a.len
    println(a.map(it.str()).join(' '))
    permutation_sort(mut a, n)
    println(a.map(it.str()).join(' '))
}
