// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: number[]): void {
  const n = a.length;
  let gap = n;
  let swapped = true;
  while (gap > 1 || swapped) {
    gap = Math.floor((gap * 10) / 13);
    if (gap === 9 || gap === 10) gap = 11;
    if (gap < 1) gap = 1;
    swapped = false;
    for (let i = 0; i + gap < n; i++) {
      const j = i + gap;
      if (a[i] > a[j]) {
        [a[i], a[j]] = [a[j], a[i]];
        swapped = true;
      }
    }
  }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
