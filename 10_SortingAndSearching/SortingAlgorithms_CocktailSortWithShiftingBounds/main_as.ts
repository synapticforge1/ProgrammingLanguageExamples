// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: i32[]): void {
  let b: i32 = 0;
  let e: i32 = a.length - 1;
  while (b <= e) {
    let nb: i32 = e;
    let ne: i32 = b;
    for (let i: i32 = b; i < e; i++) {
      if (a[i] > a[i + 1]) {
        const t: i32 = a[i];
        a[i] = a[i + 1];
        a[i + 1] = t;
        ne = i;
      }
    }
    e = ne;
    for (let i: i32 = e - 1; i >= b; i--) {
      if (a[i] > a[i + 1]) {
        const t: i32 = a[i];
        a[i] = a[i + 1];
        a[i + 1] = t;
        nb = i;
      }
    }
    b = nb + 1;
  }
}

const a: i32[] = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
