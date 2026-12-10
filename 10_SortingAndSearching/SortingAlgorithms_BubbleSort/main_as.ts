// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function bubbleSort(a: Array<i32>): Array<i32> {
  let done = false;
  while (!done) {
    done = true;
    for (let i = 1; i < a.length; i++) {
      if (a[i - 1] > a[i]) {
        done = false;
        const t = a[i - 1];
        a[i - 1] = a[i];
        a[i] = t;
      }
    }
  }
  return a;
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
bubbleSort(a);
console.log(a.join(" "));
