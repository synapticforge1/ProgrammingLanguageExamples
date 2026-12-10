// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: i32[]): void {
  const n: i32 = a.length;
  let gap: i32 = n;
  let swapped = true;
  while (gap > 1 || swapped) {
    gap = (gap * 10) / 13;
    if (gap === 9 || gap === 10) gap = 11;
    if (gap < 1) gap = 1;
    swapped = false;
    for (let i: i32 = 0; i + gap < n; i++) {
      const j: i32 = i + gap;
      if (a[i] > a[j]) {
        const t = a[i];
        a[i] = a[j];
        a[j] = t;
        swapped = true;
      }
    }
  }
}

const a: i32[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
