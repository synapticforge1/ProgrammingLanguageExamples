// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function gnome_sort(a: Array<i32>): void {
  let i: i32 = 1;
  let j: i32 = 2;
  while (i < a.length) {
    if (a[i - 1] <= a[i]) {
      i = j;
      j = j + 1;
    } else {
      const t = a[i - 1];
      a[i - 1] = a[i];
      a[i] = t;
      i = i - 1;
      if (i == 0) {
        i = j;
        j = j + 1;
      }
    }
  }
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
gnome_sort(a);
console.log(a.join(" "));
