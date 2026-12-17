// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function bubbleSort<T>(a: T[]): T[] {
  let done = false;
  while (!done) {
    done = true;
    for (let i = 1; i < a.length; i++) {
      if (a[i - 1] > a[i]) {
        done = false;
        [a[i - 1], a[i]] = [a[i], a[i - 1]];
      }
    }
  }
  return a;
}

const a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
bubbleSort(a);
console.log(a.join(" "));
