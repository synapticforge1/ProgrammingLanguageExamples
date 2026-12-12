// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function selectionSort(a: i32[]): void {
  for (let i = 0; i < a.length - 1; i++) {
    let m = i;
    for (let j = i + 1; j < a.length; j++) {
      if (a[j] < a[m]) m = j;
    }
    const t = a[i];
    a[i] = a[m];
    a[m] = t;
  }
}

function show(a: i32[]): void {
  let s = "";
  for (let i = 0; i < a.length; i++) {
    if (i > 0) s += " ";
    s += a[i].toString();
  }
  console.log(s);
}

const a: i32[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
show(a);
selectionSort(a);
show(a);
