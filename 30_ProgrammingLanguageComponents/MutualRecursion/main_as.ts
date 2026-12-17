// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function F(n: i32): i32 {
  return n == 0 ? 1 : n - M(F(n - 1));
}

function M(n: i32): i32 {
  return n == 0 ? 0 : n - F(M(n - 1));
}

let fs = "[";
let ms = "[";
for (let i = 0; i < 20; i++) {
  if (i > 0) {
    fs += ", ";
    ms += ", ";
  }
  fs += F(i).toString();
  ms += M(i).toString();
}
console.log(fs + "]");
console.log(ms + "]");
