// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn patience_sort(mut a []int, n int) {
    mut piles := []int{len: n * n}
    mut cnt := []int{len: n}
    mut np := 0
    mut i := 0
    for i < n {
        x := a[i]
        mut p := 0
        for (p < np) && (piles[((p * n) + cnt[p]) - 1] < x) {
            p = p + 1
        }
        piles[(p * n) + cnt[p]] = x
        cnt[p] = cnt[p] + 1
        if p == np {
            np = np + 1
        }
        i = i + 1
    }
    i = 0
    for i < n {
        mut best := -1
        mut q := 0
        for q < np {
            if (cnt[q] > 0) && ((best < 0) || (piles[((q * n) + cnt[q]) - 1] < piles[((best * n) + cnt[best]) - 1])) {
                best = q
            }
            q = q + 1
        }
        a[i] = piles[((best * n) + cnt[best]) - 1]
        cnt[best] = cnt[best] - 1
        i = i + 1
    }
}

fn main() {
    mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    n := a.len
    println(a.map(it.str()).join(' '))
    patience_sort(mut a, n)
    println(a.map(it.str()).join(' '))
}
