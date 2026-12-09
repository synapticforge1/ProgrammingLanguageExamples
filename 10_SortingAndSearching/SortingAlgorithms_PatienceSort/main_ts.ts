// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function patience_sort(a: number[], n: number): void {
    const piles: number[] = new Array(n * n).fill(0);
    const cnt: number[] = new Array(n).fill(0);
    let np: number = 0;
    let i: number = 0;
    while (i < n) {
        const x: number = a[i];
        let p: number = 0;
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
        let best: number = -1;
        let q: number = 0;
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

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: number = a.length;
console.log(a.join(" "));
patience_sort(a, n);
console.log(a.join(" "));
