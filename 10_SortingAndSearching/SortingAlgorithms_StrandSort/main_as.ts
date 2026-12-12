// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge two sorted arrays
function strandSortRange(x: Array<i32>, y: Array<i32>): Array<i32> {
  const out = new Array<i32>();
  let i: i32 = 0, j: i32 = 0;
  while (i < x.length && j < y.length) {
    if (x[i] <= y[j]) { out.push(x[i]); i++; } else { out.push(y[j]); j++; }
  }
  while (i < x.length) { out.push(x[i]); i++; }
  while (j < y.length) { out.push(y[j]); j++; }
  return out;
}

// repeatedly pull an ascending strand out of the input and merge it into the result
function strandSort(a: Array<i32>): void {
  let rem = a.slice(0);
  let res = new Array<i32>();
  while (rem.length > 0) {
    const sub = new Array<i32>();
    sub.push(rem[0]);
    const keep = new Array<i32>();
    for (let k: i32 = 1; k < rem.length; k++) {
      const x = rem[k];
      if (x >= sub[sub.length - 1]) sub.push(x);
      else keep.push(x);
    }
    rem = keep;
    res = strandSortRange(res, sub);
  }
  for (let i: i32 = 0; i < a.length; i++) a[i] = res[i];
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
strandSort(a);
console.log(a.join(" "));
