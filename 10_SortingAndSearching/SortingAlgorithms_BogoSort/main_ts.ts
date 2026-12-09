// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
let state = 12345;
function rnd(): number {
  state = (state * 1664525 + 1013904223) % 4294967296;
  return Math.floor(state / 65536);
}

function isSorted(a: number[]): boolean {
  for (let i = 1; i < a.length; i++) {
    if (a[i] < a[i - 1]) return false;
  }
  return true;
}

function shuffle(a: number[]): void {
  for (let i = a.length - 1; i >= 1; i--) {
    const j = rnd() % (i + 1);
    [a[i], a[j]] = [a[j], a[i]];
  }
}

function bogosort(a: number[]): number {
  let count = 0;
  while (!isSorted(a)) {
    shuffle(a);
    count++;
  }
  return count;
}

const a: number[] = [4, 2, 5, 1, 3, 2];
console.log(a.join(" "));
const count = bogosort(a);
console.log(a.join(" "));
