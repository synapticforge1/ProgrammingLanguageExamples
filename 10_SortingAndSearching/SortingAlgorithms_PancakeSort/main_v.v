// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn flip(mut a []int, k int) {
    mut lo := 0
    mut hi := k
    for lo < hi {
        a[lo], a[hi] = a[hi], a[lo]
        lo = lo + 1
        hi = hi - 1
    }
}

fn pancake_sort(mut a []int, n int) {
    mut top := n
    for top > 1 {
        mut mx := 0
        mut i := 1
        for i < top {
            if a[i] > a[mx] {
                mx = i
            }
            i = i + 1
        }
        if mx != (top - 1) {
            if mx > 0 {
                flip(mut a, mx)
            }
            flip(mut a, top - 1)
        }
        top = top - 1
    }
}

fn main() {
    mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    n := a.len
    println(a.map(it.str()).join(' '))
    pancake_sort(mut a, n)
    println(a.map(it.str()).join(' '))
}
