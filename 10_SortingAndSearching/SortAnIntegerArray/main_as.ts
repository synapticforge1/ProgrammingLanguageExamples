// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const nums: i32[] = [2, 4, 3, 1, 2];
console.log(nums.join(" "));
nums.sort((a: i32, b: i32): i32 => a - b);
console.log(nums.join(" "));
