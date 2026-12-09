/**
 * SortSpeedDemons.ts - Stack-Safe Ultimate Hybrid
 */

// --- 1. CORE UTILITIES ---
function reverseRange(arr: number[], start: number, end: number): void {
  while (start < end) {
    const temp = arr[start];
    arr[start] = arr[end];
    arr[end] = temp;
    start++;
    end--;
  }
}

// Helper to avoid spread operator RangeErrors on 1M elements
function findMinMax(arr: number[]): [number, number] {
  let min = arr[0], max = arr[0];
  for (let i = 1; i < arr.length; i++) {
    if (arr[i] < min) min = arr[i];
    if (arr[i] > max) max = arr[i];
  }
  return [min, max];
}

// --- 2. SPECIALIST: PDQSort ---
function insertionSort(arr: number[], low: number, high: number): void {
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

function heapify(arr: number[], n: number, i: number, offset: number): void {
  let largest = i;
  const l = 2 * i + 1;
  const r = 2 * i + 2;
  if (l < n && arr[offset + l] > arr[offset + largest]) largest = l;
  if (r < n && arr[offset + r] > arr[offset + largest]) largest = r;
  if (largest !== i) {
    [arr[offset + i], arr[offset + largest]] = [arr[offset + largest], arr[offset + i]];
    heapify(arr, n, largest, offset);
  }
}

function heapSort(arr: number[], low: number, high: number): void {
  const n = high - low + 1;
  for (let i = Math.floor(n / 2) - 1; i >= 0; i--) heapify(arr, n, i, low);
  for (let i = n - 1; i > 0; i--) {
    [arr[low], arr[low + i]] = [arr[low + i], arr[low]];
    heapify(arr, i, 0, low);
  }
}

function pdqSort(arr: number[], low = 0, high = arr.length - 1, limit?: number): void {
  if (limit === undefined) limit = Math.floor(Math.log2(arr.length)) * 2;
  while (high - low > 16) {
    if (limit === 0) {
      heapSort(arr, low, high);
      return;
    }
    limit--;
    const mid = (low + high) >> 1;
    const pivot = [arr[low], arr[mid], arr[high]].sort((a,b) => a-b)[1];
    let i = low - 1, j = high + 1;
    while (true) {
      do { i++; } while (arr[i] < pivot);
      do { j--; } while (arr[j] > pivot);
      if (i >= j) break;
      [arr[i], arr[j]] = [arr[j], arr[i]];
    }
    if (j - low < high - j) { pdqSort(arr, low, j, limit); low = j + 1; }
    else { pdqSort(arr, j + 1, high, limit); high = j; }
  }
  insertionSort(arr, low, high);
}

// --- 3. SPECIALIST: Radix Sort ---
function radixSort(arr: number[], min: number, max: number): void {
  const n = arr.length;
  const shift = min < 0 ? -min : 0;
  let currentMax = max;
  if (shift !== 0) {
    for (let i = 0; i < n; i++) arr[i] += shift;
    currentMax += shift;
  }

  const output = new Array(n);
  for (let exp = 1; Math.floor(currentMax / exp) > 0; exp *= 10) {
    const count = new Array(10).fill(0);
    for (let i = 0; i < n; i++) count[Math.floor(arr[i] / exp) % 10]++;
    for (let i = 1; i < 10; i++) count[i] += count[i - 1];
    for (let i = n - 1; i >= 0; i--) {
      const digit = Math.floor(arr[i] / exp) % 10;
      output[count[digit] - 1] = arr[i];
      count[digit]--;
    }
    for (let i = 0; i < n; i++) arr[i] = output[i];
  }

  if (shift !== 0) {
    for (let i = 0; i < n; i++) arr[i] -= shift;
  }
}

// --- 4. THE MASTER HYBRID: DENO_HYBRID ---
function denoHybridSort(arr: number[]): void {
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
    if (val !== prev) allSame = false;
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

// --- 5. BENCHMARK RUNNER ---
const sizes = [1000, 10000, 100000, 1000000];
const scenarios = ["ones", "ascending", "random", "descending"];

console.log(`${"Algorithm".padEnd(20)} ${sizes.map(s => s.toString().padEnd(10)).join("")}`);

for (const scene of scenarios) {
  console.log(`\n--- Data: ${scene} ---`);
  
  const algos = [
    { name: "timsort_builtin", func: (arr: number[]) => arr.sort((a, b) => a - b) },
    { name: "pdq_manual", func: (arr: number[]) => pdqSort(arr) },
    { name: "radix_manual", func: (arr: number[]) => {
        const [min, max] = findMinMax(arr);
        radixSort(arr, min, max);
    }},
    { name: "DENO_HYBRID", func: (arr: number[]) => denoHybridSort(arr) }
  ];

  for (const algo of algos) {
    let row = algo.name.padEnd(20);
    for (const size of sizes) {
      let data: number[];
      if (scene === "ones") data = new Array(size).fill(1);
      else if (scene === "ascending") data = Array.from({length: size}, (_, i) => i);
      else if (scene === "descending") data = Array.from({length: size}, (_, i) => size - i);
      else data = Array.from({length: size}, () => Math.floor(Math.random() * size));

      const start = performance.now();
      algo.func(data);
      const end = performance.now();
      row += ((end - start) / 1000).toFixed(4).padEnd(11);
    }
    console.log(row);
  }
}