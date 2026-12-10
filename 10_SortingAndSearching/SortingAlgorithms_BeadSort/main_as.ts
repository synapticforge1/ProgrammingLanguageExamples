// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function beadSort(a: i32[]): void {
  const n: i32 = a.length;
  let mx: i32 = a[0];
  for (let i: i32 = 1; i < n; i++) {
    if (a[i] > mx) mx = a[i];
  }
  const beads = new Uint8Array(n * mx);
  for (let i: i32 = 0; i < n; i++) {
    for (let j: i32 = 0; j < a[i]; j++) beads[i * mx + j] = 1;
  }
  for (let j: i32 = 0; j < mx; j++) {
    let sum: i32 = 0;
    for (let i: i32 = 0; i < n; i++) {
      sum += beads[i * mx + j];
      beads[i * mx + j] = 0;
    }
    for (let i: i32 = n - sum; i < n; i++) beads[i * mx + j] = 1;
  }
  for (let i: i32 = 0; i < n; i++) {
    let j: i32 = 0;
    while (j < mx && beads[i * mx + j] == 1) j++;
    a[i] = j;
  }
}

const x: i32[] = [5, 3, 1, 7, 4, 1, 1, 20];
console.log(x.join(" "));
beadSort(x);
console.log(x.join(" "));
