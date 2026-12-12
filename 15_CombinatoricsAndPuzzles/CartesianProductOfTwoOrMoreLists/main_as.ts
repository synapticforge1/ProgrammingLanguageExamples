// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function cartesianProduct(lists: Array<Array<i32>>): Array<Array<i32>> {
  let res: Array<Array<i32>> = [];
  if (lists.length > 0) {
    const first = lists[0];
    for (let k = 0; k < first.length; k++) {
      res.push([first[k]]);
    }
  }
  for (let n = 1; n < lists.length; n++) {
    const l = lists[n];
    const tmp: Array<Array<i32>> = [];
    for (let a = 0; a < res.length; a++) {
      const r = res[a];
      for (let b = 0; b < l.length; b++) {
        const tmpEl = r.slice(0);
        tmpEl.push(l[b]);
        tmp.push(tmpEl);
      }
    }
    res = tmp;
  }
  return res;
}

function show(x: Array<i32>): string {
  let s = "[";
  for (let i = 0; i < x.length; i++) {
    if (i > 0) s += ", ";
    s += x[i].toString();
  }
  return s + "]";
}

function showAll(x: Array<Array<i32>>): string {
  let s = "[";
  for (let i = 0; i < x.length; i++) {
    if (i > 0) s += ", ";
    s += show(x[i]);
  }
  return s + "]";
}

function run(cs: Array<Array<i32>>): void {
  let s = "";
  for (let i = 0; i < cs.length; i++) {
    if (i > 0) s += " x ";
    s += show(cs[i]);
  }
  console.log(s + "\n" + showAll(cartesianProduct(cs)) + "\n");
}

const empty: Array<i32> = [];
run([[1, 2], [3, 4]]);
run([[3, 4], [1, 2]]);
run([[1, 2], empty]);
run([empty, [1, 2]]);
run([[1776, 1789], [7, 12], [4, 14, 23], [0, 1]]);
run([[1, 2, 3], [30], [500, 100]]);
run([[1, 2, 3], empty, [500, 100]]);
