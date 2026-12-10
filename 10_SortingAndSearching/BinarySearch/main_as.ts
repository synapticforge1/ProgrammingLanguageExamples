// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function bsearch(a: i32[], x: i32): i32 {
  let i: i32 = 0, j: i32 = a.length - 1;
  while (i <= j) {
    const k: i32 = i + (j - i) / 2;
    if (a[k] == x) return k;
    else if (a[k] < x) i = k + 1;
    else j = k - 1;
  }
  return -1;
}

function bsearchR(a: i32[], x: i32, i: i32, j: i32): i32 {
  if (j < i) return -1;
  const k: i32 = i + (j - i) / 2;
  if (a[k] == x) return k;
  else if (a[k] < x) return bsearchR(a, x, k + 1, j);
  return bsearchR(a, x, i, k - 1);
}

function report(x: i32, i: i32): void {
  console.log(i >= 0 ? `${x} is at index ${i}.` : `${x} is not found.`);
}

const a: i32[] = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782];
report(2, bsearch(a, 2));
report(782, bsearch(a, 782));
report(5, bsearchR(a, 5, 0, a.length - 1));
report(-31, bsearchR(a, -31, 0, a.length - 1));
