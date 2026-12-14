// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const STX = "\x02";
const ETX = "\x03";

function compareStrings(a: string, b: string): i32 {
  return a > b ? 1 : a < b ? -1 : 0;
}

// Returns null when s holds STX or ETX.
function bwt(s: string): string | null {
  if (s.includes(STX) || s.includes(ETX)) {
    return null;
  }
  const ss = STX + s + ETX;
  const table = new Array<string>(ss.length);
  for (let i = 0; i < ss.length; i++) {
    table[i] = ss.slice(i) + ss.slice(0, i);
  }
  table.sort(compareStrings);
  let out = "";
  for (let i = 0; i < table.length; i++) {
    out += table[i].charAt(table[i].length - 1);
  }
  return out;
}

function ibwt(r: string): string {
  const len = r.length;
  const table = new Array<string>(len);
  for (let i = 0; i < len; i++) table[i] = "";
  for (let i = 0; i < len; i++) {
    for (let j = 0; j < len; j++) {
      table[j] = r.charAt(j) + table[j];
    }
    table.sort(compareStrings);
  }
  for (let i = 0; i < len; i++) {
    if (table[i].endsWith(ETX)) {
      return table[i].slice(1, len - 1);
    }
  }
  return "";
}

function makePrintable(s: string): string {
  return s.replaceAll(STX, "^").replaceAll(ETX, "|");
}

const tests: Array<string> = [
  "banana",
  "appellee",
  "dogwood",
  "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
  "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
  "\x02ABC\x03",
];

for (let k = 0; k < tests.length; k++) {
  const test = tests[k];
  console.log(makePrintable(test));
  const r = bwt(test);
  if (r === null) {
    console.log(" --> String can't contain STX or ETX");
    continue;
  }
  console.log(" --> " + makePrintable(r));
  console.log(" --> " + makePrintable(ibwt(r)) + "\n");
}
