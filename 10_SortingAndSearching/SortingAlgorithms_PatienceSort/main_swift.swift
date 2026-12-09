// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func patience_sort(_ a: inout [Int], _ n: Int) {
    var piles = [Int](repeating: 0, count: n * n)
    var cnt = [Int](repeating: 0, count: n)
    var np = 0
    var i = 0
    while i < n {
        let x = a[i]
        var p = 0
        while (p < np) && (piles[((p * n) + cnt[p]) - 1] < x) {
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
    while i < n {
        var best = -1
        var q = 0
        while q < np {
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

func show(_ a: [Int]) {
    print(a.map { String($0) }.joined(separator: " "))
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
let n = a.count
show(a)
patience_sort(&a, n)
show(a)
