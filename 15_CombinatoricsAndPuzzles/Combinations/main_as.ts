// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const m: i32 = 3;
const n: i32 = 5;
const combination: Array<i32> = new Array<i32>(m);

function generate(k: i32): void {
  if (k >= m) {
    let line = "";
    for (let i = 0; i < m; i++) {
      if (i > 0) line += " ";
      line += combination[i].toString();
    }
    console.log(line);
  } else {
    for (let j: i32 = 0; j < n; j++) {
      if (k == 0 || j > combination[k - 1]) {
        combination[k] = j;
        generate(k + 1);
      }
    }
  }
}

generate(0);
