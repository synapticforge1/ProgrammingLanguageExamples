// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function quickSort(array: Array<i32>): void {
  if (array.length <= 1) {
    return;
  }
  sort(array, 0, array.length - 1);
}

function sort(array: Array<i32>, low: i32, high: i32): void {
  if (low < high) {
    const partIndex = partition(array, low, high);
    sort(array, low, partIndex - 1);
    sort(array, partIndex + 1, high);
  }
}

function partition(array: Array<i32>, low: i32, high: i32): i32 {
  const pivot: i32 = array[high];
  let i: i32 = low - 1;
  for (let j = low; j <= high - 1; j++) {
    if (numberComparator(array[j], pivot) == -1) {
      i = i + 1;
      swap(array, i, j);
    }
  }
  if (numberComparator(array[high], array[i + 1]) == -1) {
    swap(array, i + 1, high);
  }
  return i + 1;
}

function swap(array: Array<i32>, i: i32, j: i32): void {
  const newJ: i32 = array[i];
  array[i] = array[j];
  array[j] = newJ;
}

function numberComparator(o1: i32, o2: i32): i32 {
  if (o1 < o2) {
    return -1;
  } else if (o1 == o2) {
    return 0;
  }
  return 1;
}

function show(a: Array<i32>): void {
  let s = "";
  for (let k = 0; k < a.length; k++) {
    if (k > 0) s += " ";
    s += a[k].toString();
  }
  console.log(s);
}

const a: Array<i32> = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
show(a);
quickSort(a);
show(a);
