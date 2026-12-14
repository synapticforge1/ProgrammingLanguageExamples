// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const a1: Array<string> = ["a", "b", "c"];
const a2: Array<string> = ["A", "B", "C"];
const a3: Array<i32> = [1, 2, 3];
for (let i = 0; i < a1.length; i++) {
  console.log(a1[i] + a2[i] + a3[i].toString());
}
