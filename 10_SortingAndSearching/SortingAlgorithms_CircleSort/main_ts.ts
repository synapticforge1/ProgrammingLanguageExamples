// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Circle sort on the half-open range [lo, hi); returns the number of swaps.
function circleSortInner(a: number[], lo: number, hi: number): number {
  const n = hi - lo;
  if (n < 2) return 0;
  let swaps = 0;
  const m = Math.floor(n / 2);
  for (let i = 0; i < m; i++) {
    if (a[hi - (i + 1)] < a[lo + i]) {
      [a[hi - (i + 1)], a[lo + i]] = [a[lo + i], a[hi - (i + 1)]];
      swaps++;
    }
  }
  if ((n & 1) === 1 && a[lo + m] < a[lo + m - 1]) {
    [a[lo + m], a[lo + m - 1]] = [a[lo + m - 1], a[lo + m]];
    swaps++;
  }
  return swaps + circleSortInner(a, lo, lo + m) + circleSortInner(a, lo + m, hi);
}

function sortArray(a: number[]): void {
  while (circleSortInner(a, 0, a.length) !== 0) { /* repeat until no swaps */ }
}

const a: number[] = [5, -1, 101, -4, 0, 1, 8, 6, 2, 3];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
