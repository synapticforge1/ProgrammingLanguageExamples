// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function patience_sort(a: Array<i32>, n: i32): void {
    const piles = new Array<i32>(n * n).fill(0);
    const cnt = new Array<i32>(n).fill(0);
    let np: i32 = 0;
    let i: i32 = 0;
    while (i < n) {
        const x: i32 = a[i];
        let p: i32 = 0;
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
        let best: i32 = -1;
        let q: i32 = 0;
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

function show(a: Array<i32>): string {
    let s = "";
    for (let i = 0; i < a.length; i++) {
        if (i > 0) s += " ";
        s += a[i].toString();
    }
    return s;
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: i32 = a.length;
console.log(show(a));
patience_sort(a, n);
console.log(show(a));
