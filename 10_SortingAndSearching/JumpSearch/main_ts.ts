// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.

function jumpSearch(a: number[], val: number): number {
  const length = a.length;
  const jump = Math.trunc(Math.sqrt(length));
  let left = 0, right = 0;
  while (left < length && a[left] <= val) {
    right = Math.min(length - 1, left + jump);
    if (a[left] <= val && a[right] >= val) break;
    left += jump;
  }
  if (left >= length || a[left] > val) return -1;
  right = Math.min(length - 1, right);
  for (let i = left; i <= right && a[i] <= val; i++) {
    if (a[i] === val) return i;
  }
  return -1;
}

function show(a: number[], val: number): void {
  const index = jumpSearch(a, val);
  console.log(index >= 0 ? `${val}: index ${index}` : `${val}: not in the list`);
}

function printList(a: number[]): void {
  console.log(`[${a.join(", ")}]`);
}

const numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
printList(numbers);
for (const val of [5, 1, 9, 0, 10]) show(numbers, val);

const primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
printList(primes);
for (const val of [2, 3, 13, 29, 31, 1, 12, 40]) show(primes, val);
