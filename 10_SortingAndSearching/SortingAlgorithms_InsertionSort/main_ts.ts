// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function insertion_sort(a: number[], n: number): void {
    let i: number = 1;
    while (i < n) {
        const x: number = a[i];
        let j: number = i - 1;
        while ((j >= 0) && (a[j] > x)) {
            a[j + 1] = a[j];
            j = j - 1;
        }
        a[j + 1] = x;
        i = i + 1;
    }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: number = a.length;
console.log(a.join(" "));
insertion_sort(a, n);
console.log(a.join(" "));
