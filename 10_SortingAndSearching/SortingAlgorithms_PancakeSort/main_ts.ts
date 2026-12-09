// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function flip(a: number[], k: number): void {
    let lo: number = 0;
    let hi: number = k;
    while (lo < hi) {
        {
            const swap_t: number = a[lo];
            a[lo] = a[hi];
            a[hi] = swap_t;
        }
        lo = lo + 1;
        hi = hi - 1;
    }
}

function pancake_sort(a: number[], n: number): void {
    let top: number = n;
    while (top > 1) {
        let mx: number = 0;
        let i: number = 1;
        while (i < top) {
            if (a[i] > a[mx]) {
                mx = i;
            }
            i = i + 1;
        }
        if (mx != (top - 1)) {
            if (mx > 0) {
                flip(a, mx);
            }
            flip(a, top - 1);
        }
        top = top - 1;
    }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: number = a.length;
console.log(a.join(" "));
pancake_sort(a, n);
console.log(a.join(" "));
