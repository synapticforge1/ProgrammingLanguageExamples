// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Circle sort on the half-open range [lo, hi); returns the number of swaps.
function circleSortInner(a: Array<i32>, lo: i32, hi: i32): i32 {
  const n: i32 = hi - lo;
  if (n < 2) return 0;
  let swaps: i32 = 0;
  const m: i32 = n / 2;
  for (let i: i32 = 0; i < m; i++) {
    if (a[hi - (i + 1)] < a[lo + i]) {
      const t: i32 = a[lo + i];
      a[lo + i] = a[hi - (i + 1)];
      a[hi - (i + 1)] = t;
      swaps++;
    }
  }
  if ((n & 1) == 1 && a[lo + m] < a[lo + m - 1]) {
    const t: i32 = a[lo + m];
    a[lo + m] = a[lo + m - 1];
    a[lo + m - 1] = t;
    swaps++;
  }
  return swaps + circleSortInner(a, lo, lo + m) + circleSortInner(a, lo + m, hi);
}

function sortArray(a: Array<i32>): void {
  while (circleSortInner(a, 0, a.length) != 0) { /* repeat until no swaps */ }
}

function show(a: Array<i32>): void {
  let s = "";
  for (let i = 0; i < a.length; i++) {
    if (i > 0) s += " ";
    s += a[i].toString();
  }
  console.log(s);
}

const a: Array<i32> = [5, -1, 101, -4, 0, 1, 8, 6, 2, 3];
show(a);
sortArray(a);
show(a);
