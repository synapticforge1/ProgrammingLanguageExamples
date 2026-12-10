// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_ts.ts.
// AssemblyScript has no tuples, destructuring swaps or closures over locals, so those are written out.
// SortSpeedDemons.ts - Stack-Safe Ultimate Hybrid

// --- 1. CORE UTILITIES ---
function reverseRange(arr: Array<i32>, start: i32, end: i32): void {
  while (start < end) {
    const temp = arr[start];
    arr[start] = arr[end];
    arr[end] = temp;
    start++;
    end--;
  }
}

// Helper returning [min, max] of the array
function findMinMax(arr: Array<i32>): Array<i32> {
  let min = arr[0], max = arr[0];
  for (let i = 1; i < arr.length; i++) {
    if (arr[i] < min) min = arr[i];
    if (arr[i] > max) max = arr[i];
  }
  return [min, max];
}

// --- 2. SPECIALIST: PDQSort ---
function insertionSort(arr: Array<i32>, low: i32, high: i32): void {
  for (let i = low + 1; i <= high; i++) {
    const key = arr[i];
    let j = i - 1;
    while (j >= low && arr[j] > key) {
      arr[j + 1] = arr[j];
      j--;
    }
    arr[j + 1] = key;
  }
}

function swap(arr: Array<i32>, i: i32, j: i32): void {
  const t = arr[i];
  arr[i] = arr[j];
  arr[j] = t;
}

function heapify(arr: Array<i32>, n: i32, i: i32, offset: i32): void {
  let largest = i;
  const l = 2 * i + 1;
  const r = 2 * i + 2;
  if (l < n && arr[offset + l] > arr[offset + largest]) largest = l;
  if (r < n && arr[offset + r] > arr[offset + largest]) largest = r;
  if (largest != i) {
    swap(arr, offset + i, offset + largest);
    heapify(arr, n, largest, offset);
  }
}

function heapSort(arr: Array<i32>, low: i32, high: i32): void {
  const n = high - low + 1;
  for (let i = n / 2 - 1; i >= 0; i--) heapify(arr, n, i, low);
  for (let i = n - 1; i > 0; i--) {
    swap(arr, low, low + i);
    heapify(arr, i, 0, low);
  }
}

// median of three values (the middle one of the sorted triple)
function median3(a: i32, b: i32, c: i32): i32 {
  if (a > b) { const t = a; a = b; b = t; }
  if (b > c) { b = c; }
  return a > b ? a : b;
}

function pdqSortRange(arr: Array<i32>, low: i32, high: i32, limit: i32): void {
  while (high - low > 16) {
    if (limit == 0) {
      heapSort(arr, low, high);
      return;
    }
    limit--;
    const mid = (low + high) >> 1;
    const pivot = median3(arr[low], arr[mid], arr[high]);
    let i = low - 1, j = high + 1;
    while (true) {
      do { i++; } while (arr[i] < pivot);
      do { j--; } while (arr[j] > pivot);
      if (i >= j) break;
      swap(arr, i, j);
    }
    if (j - low < high - j) { pdqSortRange(arr, low, j, limit); low = j + 1; }
    else { pdqSortRange(arr, j + 1, high, limit); high = j; }
  }
  insertionSort(arr, low, high);
}

function pdqSort(arr: Array<i32>): void {
  // floor(log2(n)) * 2
  pdqSortRange(arr, 0, arr.length - 1, (31 - clz<i32>(arr.length)) * 2);
}

// --- 3. SPECIALIST: Radix Sort ---
function radixSort(arr: Array<i32>, min: i32, max: i32): void {
  const n = arr.length;
  const shift = min < 0 ? -min : 0;
  let currentMax = max;
  if (shift != 0) {
    for (let i = 0; i < n; i++) arr[i] += shift;
    currentMax += shift;
  }

  const output = new Array<i32>(n);
  for (let exp = 1; currentMax / exp > 0; exp *= 10) {
    const count = new Array<i32>(10).fill(0);
    for (let i = 0; i < n; i++) count[(arr[i] / exp) % 10]++;
    for (let i = 1; i < 10; i++) count[i] += count[i - 1];
    for (let i = n - 1; i >= 0; i--) {
      const digit = (arr[i] / exp) % 10;
      output[count[digit] - 1] = arr[i];
      count[digit]--;
    }
    for (let i = 0; i < n; i++) arr[i] = output[i];
  }

  if (shift != 0) {
    for (let i = 0; i < n; i++) arr[i] -= shift;
  }
}

// --- 4. THE MASTER HYBRID: DENO_HYBRID ---
function denoHybridSort(arr: Array<i32>): void {
  const n = arr.length;
  if (n <= 32) {
    insertionSort(arr, 0, n - 1);
    return;
  }

  let isSorted = true, isReverse = true, allSame = true;
  let min = arr[0], max = arr[0];

  for (let i = 1; i < n; i++) {
    const val = arr[i];
    const prev = arr[i - 1];
    if (val < prev) isSorted = false;
    if (val > prev) isReverse = false;
    if (val != prev) allSame = false;
    if (val < min) min = val;
    if (val > max) max = val;
  }

  if (isSorted || allSame) return;
  if (isReverse) {
    reverseRange(arr, 0, n - 1);
    return;
  }

  const range = max - min;
  if (range < n * 5 && min >= 0) {
    radixSort(arr, min, max);
  } else {
    pdqSort(arr);
  }
}

// Park-Miller "minstd", the same in every language: state starts at 1 for each size.
function minstdData(size: i32): Array<i32> {
  let state: i64 = 1;
  const out = new Array<i32>(size);
  for (let i = 0; i < size; i++) {
    state = (state * 48271) % 2147483647;
    out[i] = <i32>(state % (<i64>size + 1));
  }
  return out;
}

// --- 5. BENCHMARK RUNNER ---
function timsortBuiltin(arr: Array<i32>): void { arr.sort((a: i32, b: i32): i32 => a - b); }
function pdqManual(arr: Array<i32>): void { pdqSort(arr); }
function radixManual(arr: Array<i32>): void {
  const mm = findMinMax(arr);
  radixSort(arr, mm[0], mm[1]);
}
function denoHybrid(arr: Array<i32>): void { denoHybridSort(arr); }

const sizes: i32[] = [1000, 10000, 100000, 1000000];
const scenarios: string[] = ["ones", "ascending", "random", "descending"];
const algoNames: string[] = ["timsort_builtin", "pdq_manual", "radix_manual", "DENO_HYBRID"];
const algoFns: ((arr: Array<i32>) => void)[] = [timsortBuiltin, pdqManual, radixManual, denoHybrid];

// seconds with 4 decimals (AssemblyScript has no toFixed)
function fmtSecs(secs: f64): string {
  const t = <i64>Math.round(secs * 10000);
  return (t / 10000).toString() + "." + (t % 10000).toString().padStart(4, "0");
}

function err(s: string): void {
  process.stderr.write(s);
}

let head = "Algorithm".padEnd(20) + " ";
for (let s = 0; s < sizes.length; s++) head += sizes[s].toString().padEnd(10);
err(head + "\n");

for (let sc = 0; sc < scenarios.length; sc++) {
  const scene = scenarios[sc];
  err("\n--- Data: " + scene + " ---\n");
  const first = new Array<Array<i32>>();           // the first algorithm's result for each size
  for (let s = 0; s < sizes.length; s++) first.push(new Array<i32>(0));
  const agree: bool[] = [true, true, true, true];  // every result so far sorted and equal to the first

  for (let al = 0; al < algoFns.length; al++) {
    let row = algoNames[al].padEnd(20);
    for (let si = 0; si < sizes.length; si++) {
      const size = sizes[si];
      let data: Array<i32>;
      if (scene == "ones") data = new Array<i32>(size).fill(1);
      else if (scene == "ascending") {
        data = new Array<i32>(size);
        for (let i = 0; i < size; i++) data[i] = i;
      } else if (scene == "descending") {
        data = new Array<i32>(size);
        for (let i = 0; i < size; i++) data[i] = size - i;
      } else data = minstdData(size);

      const start = performance.now();
      algoFns[al](data);
      const end = performance.now();
      let good = true;
      for (let i = 1; i < size; i++) if (data[i] < data[i - 1]) { good = false; break; }
      if (al == 0) first[si] = data;
      else {
        const f = first[si];
        for (let i = 0; i < size; i++) if (data[i] != f[i]) { good = false; break; }
      }
      if (!good) agree[si] = false;

      row += fmtSecs((end - start) / 1000).padEnd(11);
    }
    err(row + "\n");
  }

  for (let si = 0; si < sizes.length; si++) {
    const size = sizes[si];
    if (!agree[si]) {
      console.log("MISMATCH in " + scene + " " + size.toString());
      process.exit(1);
    }
    const r = first[si];
    let sum: i64 = 0;
    for (let i = 0; i < size; i++) sum += r[i];
    console.log(scene.padEnd(10) + " " + size.toString().padStart(7) + ": sorted, sum " + sum.toString() + ", min " + r[0].toString() + ", max " + r[size - 1].toString());
  }
}
console.log("All sorts agree.");
