// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function flip(a: Array<i32>, k: i32): void {
  let lo: i32 = 0;
  let hi: i32 = k;
  while (lo < hi) {
    const t = a[lo];
    a[lo] = a[hi];
    a[hi] = t;
    lo++;
    hi--;
  }
}

function pancakeSort(a: Array<i32>): void {
  for (let top: i32 = a.length; top > 1; top--) {
    let mx: i32 = 0;
    for (let i: i32 = 1; i < top; i++) {
      if (a[i] > a[mx]) mx = i;
    }
    if (mx != top - 1) {
      if (mx > 0) flip(a, mx);
      flip(a, top - 1);
    }
  }
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
pancakeSort(a);
console.log(a.join(" "));
