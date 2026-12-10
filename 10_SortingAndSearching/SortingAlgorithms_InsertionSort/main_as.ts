// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function insertion_sort(a: i32[], n: i32): void {
    let i: i32 = 1;
    while (i < n) {
        const x: i32 = a[i];
        let j: i32 = i - 1;
        while ((j >= 0) && (a[j] > x)) {
            a[j + 1] = a[j];
            j = j - 1;
        }
        a[j + 1] = x;
        i = i + 1;
    }
}

const a: i32[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: i32 = a.length;
console.log(a.join(" "));
insertion_sort(a, n);
console.log(a.join(" "));
