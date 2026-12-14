// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function concatenateArrays(x: Array<i32>, y: Array<i32>): Array<i32> {
  return x.concat(y);
}

const aVec: Array<i32> = [1, 2, 3, 4, 5];
const bVec: Array<i32> = [6, 6, 6, 6, 6];
const cVec = concatenateArrays(aVec, bVec);
console.log("[" + aVec.join(", ") + "] ~ [" + bVec.join(", ") + "] => [" + cVec.join(", ") + "]");
