// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function lexOrder(n: i32): string[] {
  const first: i32 = n < 1 ? n : 1;
  const last: i32 = n < 1 ? 1 : n;
  const result: string[] = [];
  for (let i: i32 = first; i <= last; i++) {
    result.push(i.toString());
  }
  return result.sort((a: string, b: string): i32 => (a < b ? -1 : a > b ? 1 : 0));
}

function pad3(n: i32): string {
  let s = n.toString();
  while (s.length < 3) s = " " + s;
  return s;
}

console.log("In lexicographical order:\n");
const testCases: i32[] = [0, 5, 13, 21, -22];
for (let t = 0; t < testCases.length; t++) {
  const n = testCases[t];
  console.log(pad3(n) + ": [" + lexOrder(n).join(", ") + "]");
}
