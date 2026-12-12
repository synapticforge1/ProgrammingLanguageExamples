// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function inOrder(a: Array<i32>): bool {
  for (let i = 1; i < a.length; i++) {
    if (a[i - 1] > a[i]) return false;
  }
  return true;
}

function swapAt(a: Array<i32>, i: i32, j: i32): void {
  const t = a[i];
  a[i] = a[j];
  a[j] = t;
}

function reverseFrom(a: Array<i32>, lo: i32, hi: i32): void {
  while (lo < hi) {
    swapAt(a, lo, hi);
    lo++;
    hi--;
  }
}

// Advance a to its next permutation in lexicographic order; the last one wraps to the first.
function nextPermutation(a: Array<i32>): void {
  const n = a.length;
  let i = n - 2;
  while (i >= 0 && a[i] >= a[i + 1]) {
    i--;
  }
  if (i < 0) {
    reverseFrom(a, 0, n - 1);
    return;
  }
  let j = n - 1;
  while (a[j] <= a[i]) {
    j--;
  }
  swapAt(a, i, j);
  reverseFrom(a, i + 1, n - 1);
}

function permutationSort(a: Array<i32>): void {
  while (!inOrder(a)) {
    nextPermutation(a);
  }
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83];
console.log(a.join(" "));
permutationSort(a);
console.log(a.join(" "));
