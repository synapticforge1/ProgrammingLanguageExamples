// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function shellSort(a: i32[]): void {
  for (let h: i32 = a.length / 2; h > 0; h = h / 2) {
    for (let i: i32 = h; i < a.length; i++) {
      const t = a[i];
      let j: i32 = i;
      for (; j >= h && a[j - h] > t; j -= h) a[j] = a[j - h];
      a[j] = t;
    }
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
shellSort(a);
show(a);
