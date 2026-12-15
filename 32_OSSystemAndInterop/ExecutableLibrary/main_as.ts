// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
// ---- the library ----
function hailstone(start: i64): Array<i64> {
  let n = start;
  const seq = new Array<i64>();
  seq.push(n);
  while (n > 1) {
    n = (n & 1) == 1 ? 3 * n + 1 : n / 2;
    seq.push(n);
  }
  return seq;
}

function list(a: Array<i64>, from: i32, to: i32): string {
  let s = "[";
  for (let i = from; i < to; i++) {
    if (i > from) s += ", ";
    s += a[i].toString();
  }
  return s + "]";
}

// The library's own demo.
function libraryMain(): void {
  const h = hailstone(27);
  console.log("hailstone(27) has " + h.length.toString() + " elements, starts with " + list(h, 0, 4) +
    " and ends with " + list(h, h.length - 4, h.length) + ".");
  let maxLen: i32 = 0;
  let maxN: i32 = 0;
  for (let i: i32 = 1; i < 100000; i++) {
    const len = hailstone(i).length;
    if (len > maxLen) {
      maxLen = len;
      maxN = i;
    }
  }
  console.log("Maximum length " + maxLen.toString() + " was found for hailstone(" + maxN.toString() + ") for numbers <100,000");
}

// ---- the client ----
libraryMain();

const upto: i32 = 100000;
const freq = new Array<i32>(1000).fill(0);
for (let n: i32 = 1; n < upto; n++) {
  freq[hailstone(n).length]++;
}
let bestLen: i32 = 0;
let best: i32 = 0;
for (let k: i32 = 0; k < freq.length; k++) {
  if (freq[k] > best) {
    best = freq[k];
    bestLen = k;
  }
}
console.log("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<" + upto.toString() +
  ", is " + bestLen.toString() + ". It occurs " + best.toString() + " times.");
