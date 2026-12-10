// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortArray(a: Array<i32>): void {
  let lo = a[0];
  let hi = a[0];
  for (let i = 1; i < a.length; i++) {
    if (a[i] < lo) lo = a[i];
    if (a[i] > hi) hi = a[i];
  }
  const count = new Array<i32>(hi - lo + 1).fill(0);
  for (let i = 0; i < a.length; i++) count[a[i] - lo]++;
  let z = 0;
  for (let v = lo; v <= hi; v++) {
    for (let j = 0; j < count[v - lo]; j++) a[z++] = v;
  }
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));
