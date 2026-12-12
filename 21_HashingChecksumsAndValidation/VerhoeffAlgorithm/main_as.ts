// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const d: i32[][] = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
  [2, 3, 4, 0, 1, 7, 8, 9, 5, 6], [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
  [4, 0, 1, 2, 3, 9, 5, 6, 7, 8], [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
  [6, 5, 9, 8, 7, 1, 0, 4, 3, 2], [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
  [8, 7, 6, 5, 9, 3, 2, 1, 0, 4], [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];

const inv: i32[] = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9];

const p: i32[][] = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
  [5, 8, 0, 3, 7, 9, 6, 1, 4, 2], [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
  [9, 4, 5, 3, 1, 2, 6, 8, 7, 0], [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
  [2, 7, 9, 3, 8, 0, 6, 4, 1, 5], [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

function verhoeff(s: string, validate: bool, verbose: bool): i32 {
  if (verbose) {
    const t = validate ? "Validation" : "Check digit";
    console.log("\n" + t + " calculations for " + s + ":\n");
    console.log(" i  ni  p[i,ni]   c");
    console.log("------------------");
  }
  let len: i32 = s.length;
  if (validate) len--;
  let c: i32 = 0;
  for (let i: i32 = len; i >= 0; i--) {
    const ni: i32 = (i == len && !validate) ? 0 : s.charCodeAt(i) - 48;
    assert(ni >= 0 && ni < 10);
    const pi: i32 = p[(len - i) % 8][ni];
    c = d[c][pi];
    if (verbose) {
      const k = (len - i).toString();
      console.log((k.length < 2 ? " " : "") + k + "  " + ni.toString() + "      " + pi.toString() + "    " + c.toString());
    }
  }
  if (verbose && !validate) console.log("\ninv(" + c.toString() + ") = " + inv[c].toString());
  return validate ? (c == 0 ? 1 : 0) : inv[c];
}

const ss: string[] = ["236", "12345", "123456789012"];
for (let i = 0; i < 3; i++) {
  const s = ss[i];
  const verbose = i < 2;
  const c = verhoeff(s, false, verbose);
  console.log("\nThe check digit for '" + s + "' is " + c.toString() + ".");
  for (let j = 0; j < 2; j++) {
    const sc = s + (j == 0 ? c.toString() : "9");
    const v = verhoeff(sc, true, verbose);
    console.log("\nThe validation for '" + sc + "' is " + (v != 0 ? "correct" : "incorrect") + ".");
  }
}
