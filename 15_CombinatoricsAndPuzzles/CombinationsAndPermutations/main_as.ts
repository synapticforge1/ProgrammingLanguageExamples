// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function perm(n: f64, k: f64): f64 {
  let result: f64 = 1;
  let i: f64 = 0;
  while (i < k) {
    result *= n - i;
    i += 1;
  }
  return result;
}

function comb(n: f64, k: f64): f64 {
  return perm(n, k) / perm(k, k);
}

// The arguments are whole numbers, printed with one decimal as in the shared output.
function fmt1(v: f64): string {
  return (<i64>v).toString() + ".0";
}

const P: f64 = 12;
const C: f64 = 60;
let j: f64 = 1;
let k: f64 = 10;
while (j < P) {
  console.log("P(" + fmt1(P) + "," + fmt1(j) + ") = " + (<i64>Math.floor(perm(P, j))).toString());
  j += 1;
}
while (k < C) {
  console.log("C(" + fmt1(C) + "," + fmt1(k) + ") = " + (<i64>Math.floor(comb(C, k))).toString());
  k += 10;
}
