// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function stoogeSortRange(a: number[], i: number, j: number): void {
  if (a[j] < a[i]) [a[i], a[j]] = [a[j], a[i]];
  if (j - i > 1) {
    const t = Math.floor((j - i + 1) / 3);
    stoogeSortRange(a, i, j - t);
    stoogeSortRange(a, i + t, j);
    stoogeSortRange(a, i, j - t);
  }
}

function stoogeSort(a: number[]): void {
  stoogeSortRange(a, 0, a.length - 1);
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
stoogeSort(a);
console.log(a.join(" "));
