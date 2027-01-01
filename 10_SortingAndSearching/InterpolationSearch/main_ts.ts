// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

function interpolationSearch(a: number[], val: number): number {
  let low = 0;
  let high = a.length - 1;
  while (low <= high && val >= a[low] && val <= a[high]) {
    if (a[low] === a[high]) return low; // val lies between two equal numbers, so it is that number
    const index = low + Math.trunc((high - low) / (a[high] - a[low]) * (val - a[low]));
    if (a[index] === val) return index;
    if (a[index] < val) low = index + 1;
    else high = index - 1;
  }
  return -1;
}

function show(a: number[], val: number): void {
  const index = interpolationSearch(a, val);
  console.log(index >= 0 ? `${val}: index ${index}` : `${val}: not in the list`);
}

function printList(a: number[]): void {
  console.log(`[${a.join(", ")}]`);
}

const numbers = [1, 2, 3, 4, 5, 6, 7, 8];
printList(numbers);
for (const val of [6, 1, 8, 0, 9]) show(numbers, val);

const primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
printList(primes);
for (const val of [2, 3, 13, 29, 31, 1, 12, 40]) show(primes, val);

const single = [4];
printList(single);
show(single, 4);
