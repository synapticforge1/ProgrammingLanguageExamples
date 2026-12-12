// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function stoogeSortRange(a: Array<i32>, i: i32, j: i32): void {
  if (a[j] < a[i]) {
    const t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
  if (j - i > 1) {
    const t: i32 = (j - i + 1) / 3;
    stoogeSortRange(a, i, j - t);
    stoogeSortRange(a, i + t, j);
    stoogeSortRange(a, i, j - t);
  }
}

function stoogeSort(a: Array<i32>): void {
  stoogeSortRange(a, 0, a.length - 1);
}

function show(a: Array<i32>): void {
  let s = "";
  for (let k = 0; k < a.length; k++) {
    if (k > 0) s += " ";
    s += a[k].toString();
  }
  console.log(s);
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
show(a);
stoogeSort(a);
show(a);
