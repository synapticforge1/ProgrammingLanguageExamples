// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Written for this collection from the task description (Rosetta Code has no TypeScript solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge two sorted arrays
function strandSortRange(x: number[], y: number[]): number[] {
  const out: number[] = [];
  let i = 0, j = 0;
  while (i < x.length && j < y.length) out.push(x[i] <= y[j] ? x[i++] : y[j++]);
  while (i < x.length) out.push(x[i++]);
  while (j < y.length) out.push(y[j++]);
  return out;
}

// repeatedly pull an ascending strand out of the input and merge it into the result
function strandSort(a: number[]): void {
  let rem = [...a];
  let res: number[] = [];
  while (rem.length > 0) {
    const sub = [rem[0]];
    const keep: number[] = [];
    for (const x of rem.slice(1)) {
      if (x >= sub[sub.length - 1]) sub.push(x);
      else keep.push(x);
    }
    rem = keep;
    res = strandSortRange(res, sub);
  }
  for (let i = 0; i < a.length; i++) a[i] = res[i];
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
strandSort(a);
console.log(a.join(" "));
