// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function lex_sort(n) {
  let a = [];
  const lims = n > 0 ? [1, n] : [n, 1];
  for (let i = lims[0]; i <= lims[1]; i++) {
    a.push(i);
  }
  return a.toSorted();
}

console.log("In lexicographical order:\n");
for (const n of [0, 5, 13, 21, -22]) {
  console.log(`${String(n).padStart(3)}: [${lex_sort(n).join(", ")}]`);
}
