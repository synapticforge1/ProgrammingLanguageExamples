// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
function binarySearch(lys: number[], val: number): number {
  let first = 0;
  let last = lys.length - 1;
  let index = -1;
  while (first <= last && index === -1) {
    const mid = Math.floor((first + last) / 2);
    if (lys[mid] === val) index = mid;
    else if (val < lys[mid]) last = mid - 1;
    else first = mid + 1;
  }
  return index;
}

function exponentialSearch(lys: number[], val: number): number {
  if (lys[0] === val) return 0;
  let index = 1;
  while (index < lys.length && lys[index] <= val) index *= 2;
  return binarySearch(lys.slice(0, Math.min(index, lys.length)), val);
}

function show(lys: number[], val: number): void {
  const index = exponentialSearch(lys, val);
  console.log(index >= 0 ? `${val}: index ${index}` : `${val}: not in the list`);
}

const numbers: number[] = [1, 2, 3, 4, 5, 6, 7, 8];
console.log(`[${numbers.join(", ")}]`);
for (const val of [3, 1, 8, 0, 9]) show(numbers, val);

const primes: number[] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
console.log(`[${primes.join(", ")}]`);
for (const val of [2, 3, 13, 29, 31, 1, 12, 40]) show(primes, val);
