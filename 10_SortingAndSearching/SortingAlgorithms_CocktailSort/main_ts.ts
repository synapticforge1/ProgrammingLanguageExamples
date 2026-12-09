// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: number[]): void {
  let lo = 0;
  let hi = a.length - 1;
  let swapped = true;
  while (swapped) {
    swapped = false;
    for (let i = lo; i < hi; i++) {
      if (a[i] > a[i + 1]) {
        [a[i], a[i + 1]] = [a[i + 1], a[i]];
        swapped = true;
      }
    }
    if (!swapped) break;
    swapped = false;
    hi--;
    for (let i = hi - 1; i >= lo; i--) {
      if (a[i] > a[i + 1]) {
        [a[i], a[i + 1]] = [a[i + 1], a[i]];
        swapped = true;
      }
    }
    lo++;
  }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
