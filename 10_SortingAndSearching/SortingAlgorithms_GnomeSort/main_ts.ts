// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function gnome_sort(a: number[], n: number): void {
    let i: number = 1;
    let j: number = 2;
    while (i < n) {
        if (a[i - 1] <= a[i]) {
            i = j;
            j = j + 1;
        } else {
            {
                const swap_t: number = a[i - 1];
                a[i - 1] = a[i];
                a[i] = swap_t;
            }
            i = i - 1;
            if (i == 0) {
                i = j;
                j = j + 1;
            }
        }
    }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: number = a.length;
console.log(a.join(" "));
gnome_sort(a, n);
console.log(a.join(" "));
