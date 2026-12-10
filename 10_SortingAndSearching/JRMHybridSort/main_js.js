// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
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

// Park-Miller "minstd": state starts at 1 for each size.
let seed = 0;
function minstd() {
  seed = (seed * 48271) % 2147483647;
  return seed;
}

function makeData(scene, size) {
  const d = new Int32Array(size);
  seed = 1;
  for (let i = 0; i < size; i++) {
    if (scene === 0) d[i] = 1;
    else if (scene === 1) d[i] = i;
    else if (scene === 2) d[i] = minstd() % (size + 1);
    else d[i] = size - i;
  }
  return d;
}

const sizes = [1000, 10000, 100000, 1000000];
const scenes = ["ones", "ascending", "random", "descending"];
const names = ["typedarray_builtin", "RADIX_ENGINE", "JS_HYBRID"];
console.error("Algorithm".padEnd(20) + sizes.map(s => " " + String(s).padEnd(10)).join(""));
for (let sc = 0; sc < 4; sc++) {
  console.error(`\n--- Data: ${scenes[sc]} ---`);
  const first = [];                           // the first algorithm's result for each size
  const agree = [true, true, true, true];     // every result so far sorted and equal to the first
  for (let al = 0; al < 3; al++) {
    let row = names[al].padEnd(20);
    for (let si = 0; si < 4; si++) {
      const n = sizes[si];
      const d = makeData(sc, n);
      let sum = 0;
      for (let i = 0; i < n; i++) sum += d[i];
      const t0 = performance.now();
      if (al === 0) builtinSort(d);
      else if (al === 1) engineSort(d);
      else hybridSort(d);
      const t1 = performance.now();
      let sum2 = 0;
      for (let i = 0; i < n; i++) { sum2 += d[i]; if (i > 0 && d[i] < d[i - 1]) agree[si] = false; }
      if (sum !== sum2) agree[si] = false;
      if (al === 0) first[si] = d;
      else for (let i = 0; i < n; i++) if (d[i] !== first[si][i]) { agree[si] = false; break; }
      row += ((t1 - t0) / 1000).toFixed(4).padEnd(11);
    }
    console.error(row);
  }
  for (let si = 0; si < 4; si++) {
    const n = sizes[si];
    if (!agree[si]) { console.log(`MISMATCH in ${scenes[sc]} ${n}`); process.exit(1); }
    let sum = 0;
    for (let i = 0; i < n; i++) sum += first[si][i];
    console.log(`${scenes[sc].padEnd(10)} ${String(n).padStart(7)}: sorted, sum ${sum}, min ${first[si][0]}, max ${first[si][n - 1]}`);
  }
}
console.log("All sorts agree.");
