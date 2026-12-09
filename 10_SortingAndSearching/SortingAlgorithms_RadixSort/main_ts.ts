// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no TypeScript solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
function radixSort(a: number[]): void {
  const mn = Math.min(...a), mx = Math.max(...a);
  for (let e = 1; Math.floor((mx - mn) / e) > 0; e *= 10) {
    const buckets: number[][] = Array.from({ length: 10 }, () => []);
    for (const x of a) buckets[Math.floor((x - mn) / e) % 10].push(x);
    let k = 0;
    for (const bucket of buckets) for (const x of bucket) a[k++] = x;
  }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
radixSort(a);
console.log(a.join(" "));
