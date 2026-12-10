// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
let state: u32 = 12345;
function rnd(): u32 {
  state = state * 1664525 + 1013904223;
  return state >> 16;
}

function isSorted(a: i32[]): bool {
  for (let i = 1; i < a.length; i++) {
    if (a[i] < a[i - 1]) return false;
  }
  return true;
}

function shuffle(a: i32[]): void {
  for (let i = a.length - 1; i >= 1; i--) {
    const j = <i32>(rnd() % <u32>(i + 1));
    const t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
}

function bogosort(a: i32[]): void {
  while (!isSorted(a)) {
    shuffle(a);
  }
}

const a: i32[] = [4, 2, 5, 1, 3, 2];
console.log(a.join(" "));
bogosort(a);
console.log(a.join(" "));
