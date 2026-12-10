// Rosetta Code: Stem-and-leaf plot - https://rosettacode.org/wiki/Stem-and-leaf_plot
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const data: i32[] = [12, 127, 28, 42, 39, 113, 42, 18, 44, 118, 44, 37, 113, 124, 37, 48, 127, 36, 29, 31, 125, 139, 131, 115, 105, 132, 104, 123, 35, 113, 122, 42, 117, 119, 58, 109, 23, 105, 63, 27, 44, 105, 99, 41, 128, 121, 116, 125, 32, 61, 37, 127, 29, 113, 121, 58, 114, 126, 53, 114, 96, 25, 109, 7, 31, 141, 46, 13, 27, 43, 117, 116, 27, 7, 68, 40, 31, 115, 124, 42, 128, 52, 71, 118, 117, 38, 27, 106, 33, 117, 116, 111, 40, 119, 47, 105, 57, 122, 109, 124, 115, 43, 120, 43, 27, 27, 18, 28, 48, 125, 107, 114, 34, 133, 45, 120, 30, 127, 31, 116, 146];

function padStart(s: string, width: i32, ch: string): string {
  let r = s;
  while (r.length < width) r = ch + r;
  return r;
}

function stemplot(values: i32[], leafdigits: i32): string {
  let interval: i32 = 1;
  for (let k = 0; k < leafdigits; k++) interval *= 10;
  const sorted = values.slice().sort((a: i32, b: i32): i32 => a - b);
  const stems: i32[] = [];
  const leafs: i32[] = [];
  let stemwidth = 0;
  let leafwidth = 0;
  for (let n = 0; n < sorted.length; n++) {
    const s: i32 = sorted[n] / interval;
    const l: i32 = sorted[n] % interval;
    stems.push(s);
    leafs.push(l);
    if (s.toString().length > stemwidth) stemwidth = s.toString().length;
    if (l.toString().length > leafwidth) leafwidth = l.toString().length;
  }
  let last: i32 = stems[0] - 1;
  let out = "";
  for (let n = 0; n < stems.length; n++) {
    const s = stems[n];
    while (last < s) {
      last++;
      out += "\n" + padStart(last.toString(), stemwidth, " ") + " |";
    }
    out += " " + padStart(leafs[n].toString(), leafwidth, "0");
  }
  out += "\n\nKey:\n Stem multiplier: " + interval.toString() + "\n X | Y  =>  " + interval.toString() + "*X+Y\n";
  return out;
}

console.log(stemplot(data, 1));
