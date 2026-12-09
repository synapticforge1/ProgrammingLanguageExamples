// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function merge_sort_rec(a: number[], b: number[], lo: number, hi: number): void {
    if ((hi - lo) < 2) {
        return;
    }
    const mid: number = Math.trunc((lo + hi) / 2);
    merge_sort_rec(a, b, lo, mid);
    merge_sort_rec(a, b, mid, hi);
    let i: number = lo;
    let j: number = mid;
    let k: number = lo;
    while (k < hi) {
        if ((i < mid) && ((j >= hi) || (a[i] <= a[j]))) {
            b[k] = a[i];
            i = i + 1;
        } else {
            b[k] = a[j];
            j = j + 1;
        }
        k = k + 1;
    }
    k = lo;
    while (k < hi) {
        a[k] = b[k];
        k = k + 1;
    }
}

function merge_sort(a: number[], n: number): void {
    const b: number[] = new Array(n).fill(0);
    merge_sort_rec(a, b, 0, n);
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: number = a.length;
console.log(a.join(" "));
merge_sort(a, n);
console.log(a.join(" "));
