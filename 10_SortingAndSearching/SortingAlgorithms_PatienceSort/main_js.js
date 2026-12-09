// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function patience_sort(a, n) {
    const piles = new Array(n * n).fill(0);
    const cnt = new Array(n).fill(0);
    let np = 0;
    let i = 0;
    while (i < n) {
        const x = a[i];
        let p = 0;
        while ((p < np) && (piles[((p * n) + cnt[p]) - 1] < x)) {
            p = p + 1;
        }
        piles[(p * n) + cnt[p]] = x;
        cnt[p] = cnt[p] + 1;
        if (p == np) {
            np = np + 1;
        }
        i = i + 1;
    }
    i = 0;
    while (i < n) {
        let best = -1;
        let q = 0;
        while (q < np) {
            if ((cnt[q] > 0) && ((best < 0) || (piles[((q * n) + cnt[q]) - 1] < piles[((best * n) + cnt[best]) - 1]))) {
                best = q;
            }
            q = q + 1;
        }
        a[i] = piles[((best * n) + cnt[best]) - 1];
        cnt[best] = cnt[best] - 1;
        i = i + 1;
    }
}

const a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n = a.length;
console.log(a.join(" "));
patience_sort(a, n);
console.log(a.join(" "));
