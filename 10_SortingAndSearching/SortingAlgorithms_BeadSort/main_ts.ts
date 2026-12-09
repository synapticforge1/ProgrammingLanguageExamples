// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function beadSort(a: number[]): void {
  const n = a.length;
  const mx = Math.max(...a);
  const beads = new Uint8Array(n * mx);
  for (let i = 0; i < n; i++) {
    for (let j = 0; j < a[i]; j++) beads[i * mx + j] = 1;
  }
  for (let j = 0; j < mx; j++) {
    let sum = 0;
    for (let i = 0; i < n; i++) {
      sum += beads[i * mx + j];
      beads[i * mx + j] = 0;
    }
    for (let i = n - sum; i < n; i++) beads[i * mx + j] = 1;
  }
  for (let i = 0; i < n; i++) {
    let j = 0;
    while (j < mx && beads[i * mx + j] === 1) j++;
    a[i] = j;
  }
}

const x: number[] = [5, 3, 1, 7, 4, 1, 1, 20];
console.log(x.join(" "));
beadSort(x);
console.log(x.join(" "));
