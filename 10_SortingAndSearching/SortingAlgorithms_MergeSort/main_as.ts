// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function merge_sort_rec(a: Array<i32>, b: Array<i32>, lo: i32, hi: i32): void {
    if ((hi - lo) < 2) {
        return;
    }
    const mid: i32 = (lo + hi) / 2;
    merge_sort_rec(a, b, lo, mid);
    merge_sort_rec(a, b, mid, hi);
    let i: i32 = lo;
    let j: i32 = mid;
    let k: i32 = lo;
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

function merge_sort(a: i32[], n: i32): void {
    const b: Array<i32> = new Array<i32>(n).fill(0);
    merge_sort_rec(a, b, 0, n);
}

const a: i32[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: i32 = a.length;
console.log(a.join(" "));
merge_sort(a, n);
console.log(a.join(" "));
