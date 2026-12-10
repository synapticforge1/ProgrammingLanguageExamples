// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function qselect(v: Array<i32>, k: i32): i32 {
  let left = 0;
  let right = v.length - 1;
  while (true) {
    if (left == right) return v[left];
    let pivotValue = v[right];
    let st = left;
    for (let i = left; i < right; i++) {
      if (v[i] < pivotValue) {
        let t = v[i]; v[i] = v[st]; v[st] = t;
        st++;
      }
    }
    let t2 = v[right]; v[right] = v[st]; v[st] = t2;
    if (k == st) return v[st];
    if (k < st) right = st - 1;
    else left = st + 1;
  }
}

const x: Array<i32> = [9, 8, 7, 6, 5, 0, 1, 2, 3, 4];
let out = "[";
for (let i = 0; i < 10; i++) {
  if (i > 0) out += ", ";
  out += qselect(x.slice(0), i).toString();
}
out += "]";
console.log(out);
