// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Adapted from the Rosetta Code V solution (GFDL 1.3), rewritten because the RC "V" section is Joy-style (not Vlang) code. See ATTRIBUTION.md.
fn merge_sort_rec(mut a []int, mut b []int, lo int, hi int) {
    if (hi - lo) < 2 {
        return
    }
    mid := (lo + hi) / 2
    merge_sort_rec(mut a, mut b, lo, mid)
    merge_sort_rec(mut a, mut b, mid, hi)
    mut i := lo
    mut j := mid
    mut k := lo
    for k < hi {
        if (i < mid) && ((j >= hi) || (a[i] <= a[j])) {
            b[k] = a[i]
            i = i + 1
        } else {
            b[k] = a[j]
            j = j + 1
        }
        k = k + 1
    }
    k = lo
    for k < hi {
        a[k] = b[k]
        k = k + 1
    }
}

fn merge_sort(mut a []int, n int) {
    mut b := []int{len: n}
    merge_sort_rec(mut a, mut b, 0, n)
}

fn main() {
    mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    n := a.len
    println(a.map(it.str()).join(' '))
    merge_sort(mut a, n)
    println(a.map(it.str()).join(' '))
}
