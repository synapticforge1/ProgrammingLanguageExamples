// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function shellSort(a: number[]): void {
  for (let h = Math.floor(a.length / 2); h > 0; h = Math.floor(h / 2)) {
    for (let i = h; i < a.length; i++) {
      const t = a[i];
      let j = i;
      for (; j >= h && a[j - h] > t; j -= h) a[j] = a[j - h];
      a[j] = t;
    }
  }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
shellSort(a);
console.log(a.join(" "));
