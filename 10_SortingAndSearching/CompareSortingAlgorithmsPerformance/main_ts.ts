// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_java.java (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Sorter = (a: number[]) => void;

function swap(a: number[], i: number, j: number): void {
  const t = a[i];
  a[i] = a[j];
  a[j] = t;
}

function bubbleSort(a: number[]): void {
  let n = a.length;
  while (n !== 0) {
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

function insertionSort(a: number[]): void {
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

function quickRec(a: number[], first: number, last: number): void {
  if (last - first < 1) return;
  const pivot = a[first + Math.floor((last - first) / 2)];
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

function quickSort(a: number[]): void {
  quickRec(a, 0, a.length - 1);
}

function radixSort(a: number[]): void {
  const max = Math.max(...a);
  for (let exponent = 1; Math.floor(max / exponent) > 0; exponent *= 10) {
    const output: number[] = new Array(a.length).fill(0);
    const count: number[] = new Array(10).fill(0);
    for (let i = 0; i < a.length; i++) count[Math.floor(a[i] / exponent) % 10]++;
    for (let i = 1; i <= 9; i++) count[i] += count[i - 1];
    for (let i = a.length - 1; i >= 0; i--) {
      const t = Math.floor(a[i] / exponent) % 10;
      output[count[t] - 1] = a[i];
      count[t]--;
    }
    for (let i = 0; i < a.length; i++) a[i] = output[i];
  }
}

function shellSort(a: number[]): void {
  for (const gap of [701, 301, 132, 57, 23, 10, 4, 1]) { // Marcin Ciura's gap sequence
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

const ones = (n: number): number[] => new Array<number>(n).fill(1);
const ascending = (n: number): number[] => Array.from({ length: n }, (_, i) => i + 1);

// Fixed-seed LCG so every language produces the same sequence
function random(n: number): number[] {
  let state = 12345;
  return Array.from({ length: n }, () => {
    state = (Math.imul(state, 1103515245) + 12345) & 0x7fffffff;
    return 1 + (state >> 8) % (10 * n);
  });
}

const sorts: [string, Sorter][] = [
  ["Bubble", bubbleSort], ["Insert", insertionSort], ["Quick", quickSort], ["Radix", radixSort], ["Shell", shellSort],
];
const sequences: [string, (n: number) => number[]][] = [["All Ones", ones], ["Ascending", ascending], ["Random", random]];

for (const n of [1, 10, 100, 300]) {
  for (const [seqTitle, make] of sequences) {
    for (const [sortTitle, sort] of sorts) {
      const a = make(n);
      const start = performance.now();
      sort(a);
      const micros = Math.round((performance.now() - start) * 1000);
      let ok = true, sum = 0;
      for (let i = 0; i < a.length; i++) {
        if (i > 0 && a[i - 1] > a[i]) ok = false;
        sum += a[i];
      }
      console.log(`${seqTitle} ${sortTitle} n=${n} sorted=${ok} sum=${sum}`);
      console.error(`time ${seqTitle} ${sortTitle} n=${n}: ${micros} us`);
    }
  }
}
