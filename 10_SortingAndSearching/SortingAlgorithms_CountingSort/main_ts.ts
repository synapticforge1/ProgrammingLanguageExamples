// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: number[]): void {
  const lo = Math.min(...a);
  const hi = Math.max(...a);
  const count: number[] = new Array(hi - lo + 1).fill(0);
  for (const v of a) count[v - lo]++;
  let z = 0;
  for (let v = lo; v <= hi; v++) {
    for (let j = 0; j < count[v - lo]; j++) a[z++] = v;
  }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
