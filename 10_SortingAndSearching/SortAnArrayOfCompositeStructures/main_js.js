// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var arr = [
  {name: "David", category: "Manager"},
  {name: "Alice", category: "Sales"},
  {name: "Joanna", category: "Director"},
  {name: "Henry", category: "Admin"},
  {name: "Tim", category: "Sales"},
  {name: "Juan", category: "Admin"}
];
// compare :: a -> a -> Ordering
const compare = (a, b) => a < b ? -1 : (a > b ? 1 : 0);
// on :: (b -> b -> c) -> (a -> b) -> a -> a -> c
const on = (f, g) => (a, b) => f(g(a), g(b));

arr = arr.sort(on(compare, x => x.name)); // Sort with comparator checking the name.
for (const e of arr) console.log(`${e.name.padEnd(6)} : ${e.category}`);
