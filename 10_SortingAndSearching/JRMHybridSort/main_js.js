// JRMHybridSort - hybrid sort benchmark (original work; not a Rosetta Code task)
// Transliterated from main_py.py.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Int32Array.prototype.sort() (numeric typed-array sort) otherwise.

function builtinSort(a) { a.sort(); }

function radixSort(a, mx) {
  const n = a.length;
  let src = a, dst = new Int32Array(n);
  for (let shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8) {
    const cnt = new Int32Array(257);
    for (let i = 0; i < n; i++) cnt[((src[i] >> shift) & 255) + 1]++;
    for (let i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
    for (let i = 0; i < n; i++) dst[cnt[(src[i] >> shift) & 255]++] = src[i];
    const t = src; src = dst; dst = t;
  }
  if (src !== a) a.set(src);
}

function engineSort(a) {
  const n = a.length;
  let isSorted = true, isRev = true;
  let mn = a[0], mx = a[0];
  for (let i = 1; i < n; i++) {
    if (a[i] < a[i - 1]) isSorted = false;
    if (a[i] > a[i - 1]) isRev = false;
    if (a[i] < mn) mn = a[i];
    if (a[i] > mx) mx = a[i];
  }
  if (isSorted) return;
  if (isRev) { a.reverse(); return; }
  if (mx - mn < n * 5 && mn >= 0) radixSort(a, mx);
  else builtinSort(a);
}

function hybridSort(a) {
  const n = a.length;
  if (n < 10000) { builtinSort(a); return; }
  const f = a[0], m = a[n >> 1], l = a[n - 1];
  const structured = (f <= m && m <= l) || (f >= m && m >= l);
  if (structured) builtinSort(a);
  else engineSort(a);
}

let seed = 0;
function lcg() {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return seed;
}

function makeData(scene, size) {
  const d = new Int32Array(size);
  seed = 12345;
  for (let i = 0; i < size; i++) {
    if (scene === 0) d[i] = 1;
    else if (scene === 1) d[i] = i;
    else if (scene === 2) d[i] = (lcg() >>> 8) % (size + 1);
    else d[i] = size - i;
  }
  return d;
}

const sizes = [1000, 10000, 100000, 1000000];
const scenes = ["ones", "ascending", "random", "descending"];
const names = ["typedarray_builtin", "RADIX_ENGINE", "JS_HYBRID"];
let ok = true;
console.log("Algorithm".padEnd(20) + sizes.map(s => " " + String(s).padEnd(10)).join(""));
for (let sc = 0; sc < 4; sc++) {
  console.log(`\n--- Data: ${scenes[sc]} ---`);
  for (let al = 0; al < 3; al++) {
    let row = names[al].padEnd(20);
    for (const n of sizes) {
      const d = makeData(sc, n);
      let sum = 0;
      for (let i = 0; i < n; i++) sum += d[i];
      const t0 = performance.now();
      if (al === 0) builtinSort(d);
      else if (al === 1) engineSort(d);
      else hybridSort(d);
      const t1 = performance.now();
      let sum2 = 0;
      for (let i = 0; i < n; i++) { sum2 += d[i]; if (i > 0 && d[i] < d[i - 1]) ok = false; }
      if (sum !== sum2) ok = false;
      row += ((t1 - t0) / 1000).toFixed(4).padEnd(11);
    }
    console.log(row);
  }
}
if (!ok) { console.log("verified: FAILED"); process.exit(1); }
console.log("verified: all results sorted");
