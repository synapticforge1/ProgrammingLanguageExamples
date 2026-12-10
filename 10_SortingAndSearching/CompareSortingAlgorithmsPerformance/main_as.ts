// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Sorter = (a: Array<i32>) => void;

function swap(a: Array<i32>, i: i32, j: i32): void {
  const t = a[i];
  a[i] = a[j];
  a[j] = t;
}

function bubbleSort(a: Array<i32>): void {
  let n = a.length;
  while (n != 0) {
    let n2 = 0;
    for (let i = 1; i < n; i++) {
      if (a[i - 1] > a[i]) {
        swap(a, i, i - 1);
        n2 = i;
      }
    }
    n = n2;
  }
}

function insertionSort(a: Array<i32>): void {
  for (let index = 1; index < a.length; index++) {
    const value = a[index];
    let sub = index - 1;
    while (sub >= 0 && a[sub] > value) {
      a[sub + 1] = a[sub];
      sub--;
    }
    a[sub + 1] = value;
  }
}

function quickRec(a: Array<i32>, first: i32, last: i32): void {
  if (last - first < 1) return;
  const pivot = a[first + (last - first) / 2];
  let left = first, right = last;
  while (left <= right) {
    while (a[left] < pivot) left++;
    while (a[right] > pivot) right--;
    if (left <= right) {
      swap(a, left, right);
      left++;
      right--;
    }
  }
  if (first < right) quickRec(a, first, right);
  if (left < last) quickRec(a, left, last);
}

function quickSort(a: Array<i32>): void {
  quickRec(a, 0, a.length - 1);
}

function radixSort(a: Array<i32>): void {
  let max = a[0];
  for (let i = 1; i < a.length; i++) if (a[i] > max) max = a[i];
  const output = new Array<i32>(a.length);
  for (let exponent = 1; max / exponent > 0; exponent *= 10) {
    const count = new Array<i32>(10).fill(0);
    for (let i = 0; i < a.length; i++) count[(a[i] / exponent) % 10]++;
    for (let i = 1; i <= 9; i++) count[i] += count[i - 1];
    for (let i = a.length - 1; i >= 0; i--) {
      const t = (a[i] / exponent) % 10;
      output[count[t] - 1] = a[i];
      count[t]--;
    }
    for (let i = 0; i < a.length; i++) a[i] = output[i];
  }
}

const GAPS: i32[] = [701, 301, 132, 57, 23, 10, 4, 1]; // Marcin Ciura's gap sequence

function shellSort(a: Array<i32>): void {
  for (let g = 0; g < GAPS.length; g++) {
    const gap = GAPS[g];
    for (let i = gap; i < a.length; i++) {
      const temp = a[i];
      let j = i;
      while (j >= gap && a[j - gap] > temp) {
        a[j] = a[j - gap];
        j -= gap;
      }
      a[j] = temp;
    }
  }
}

function ones(n: i32): Array<i32> {
  return new Array<i32>(n).fill(1);
}

function ascending(n: i32): Array<i32> {
  const a = new Array<i32>(n);
  for (let i = 0; i < n; i++) a[i] = i + 1;
  return a;
}

// Fixed-seed LCG so every language produces the same sequence
function random(n: i32): Array<i32> {
  let state: i32 = 12345;
  const a = new Array<i32>(n);
  for (let i = 0; i < n; i++) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    a[i] = 1 + (state >> 8) % (10 * n);
  }
  return a;
}

const sortNames: string[] = ["Bubble", "Insert", "Quick", "Radix", "Shell"];
const sorts: Sorter[] = [bubbleSort, insertionSort, quickSort, radixSort, shellSort];
const seqNames: string[] = ["All Ones", "Ascending", "Random"];
const lengths: i32[] = [1, 10, 100, 300];

for (let l = 0; l < lengths.length; l++) {
  const n = lengths[l];
  for (let s = 0; s < 3; s++) {
    for (let k = 0; k < sorts.length; k++) {
      const a = s == 0 ? ones(n) : s == 1 ? ascending(n) : random(n);
      const start = performance.now();
      sorts[k](a);
      const micros = <i64>Math.round((performance.now() - start) * 1000);
      let ok = true;
      let sum: i32 = 0;
      for (let i = 0; i < a.length; i++) {
        if (i > 0 && a[i - 1] > a[i]) ok = false;
        sum += a[i];
      }
      console.log(seqNames[s] + " " + sortNames[k] + " n=" + n.toString() + " sorted=" + (ok ? "true" : "false") + " sum=" + sum.toString());
      process.stderr.write("time " + seqNames[s] + " " + sortNames[k] + " n=" + n.toString() + ": " + micros.toString() + " us" + "\n");
    }
  }
}
