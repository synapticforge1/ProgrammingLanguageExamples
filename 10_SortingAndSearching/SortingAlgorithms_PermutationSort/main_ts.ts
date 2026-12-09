// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function in_order(a: number[], n: number): boolean {
    let i: number = 1;
    while (i < n) {
        if (a[i - 1] > a[i]) {
            return false;
        }
        i = i + 1;
    }
    return true;
}

function next_permutation(a: number[], n: number): void {
    let i: number = n - 2;
    while ((i >= 0) && (a[i] >= a[i + 1])) {
        i = i - 1;
    }
    if (i < 0) {
        let lo: number = 0;
        let hi: number = n - 1;
        while (lo < hi) {
            {
                const swap_t: number = a[lo];
                a[lo] = a[hi];
                a[hi] = swap_t;
            }
            lo = lo + 1;
            hi = hi - 1;
        }
        return;
    }
    let j: number = n - 1;
    while (a[j] <= a[i]) {
        j = j - 1;
    }
    {
        const swap_t: number = a[i];
        a[i] = a[j];
        a[j] = swap_t;
    }
    let lo2: number = i + 1;
    let hi2: number = n - 1;
    while (lo2 < hi2) {
        {
            const swap_t: number = a[lo2];
            a[lo2] = a[hi2];
            a[hi2] = swap_t;
        }
        lo2 = lo2 + 1;
        hi2 = hi2 - 1;
    }
}

function permutation_sort(a: number[], n: number): void {
    while (!in_order(a, n)) {
        next_permutation(a, n);
    }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83];
const n: number = a.length;
console.log(a.join(" "));
permutation_sort(a, n);
console.log(a.join(" "));
