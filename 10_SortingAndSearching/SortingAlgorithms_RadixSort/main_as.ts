// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
function radixSort(a: Array<i32>): void {
  let mn: i32 = a[0];
  let mx: i32 = a[0];
  for (let i = 1; i < a.length; i++) {
    if (a[i] < mn) mn = a[i];
    if (a[i] > mx) mx = a[i];
  }
  for (let e: i64 = 1; i64(mx - mn) / e > 0; e *= 10) {
    const buckets = new Array<Array<i32>>(10);
    for (let b = 0; b < 10; b++) buckets[b] = new Array<i32>();
    for (let i = 0; i < a.length; i++) {
      const x = a[i];
      buckets[i32((i64(x - mn) / e) % 10)].push(x);
    }
    let k = 0;
    for (let b = 0; b < 10; b++) {
      const bucket = buckets[b];
      for (let j = 0; j < bucket.length; j++) a[k++] = bucket[j];
    }
  }
}

function show(a: Array<i32>): string {
  let s = "";
  for (let i = 0; i < a.length; i++) {
    if (i > 0) s += " ";
    s += a[i].toString();
  }
  return s;
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(show(a));
radixSort(a);
console.log(show(a));
