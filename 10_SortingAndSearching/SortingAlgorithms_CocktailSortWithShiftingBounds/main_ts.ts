// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: number[]): void {
  let b = 0;
  let e = a.length - 1;
  while (b <= e) {
    let nb = e;
    let ne = b;
    for (let i = b; i < e; i++) {
      if (a[i] > a[i + 1]) {
        [a[i], a[i + 1]] = [a[i + 1], a[i]];
        ne = i;
      }
    }
    e = ne;
    for (let i = e - 1; i >= b; i--) {
      if (a[i] > a[i + 1]) {
        [a[i], a[i + 1]] = [a[i + 1], a[i]];
        nb = i;
      }
    }
    b = nb + 1;
  }
}

const a: number[] = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
