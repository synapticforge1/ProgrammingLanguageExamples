// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const dim: i32[] = [4, 5]; // rows, columns
const array: Array<Array<i32>> = new Array<Array<i32>>(dim[0]);
for (let i = 0; i < dim[0]; i++) {
  array[i] = new Array<i32>(dim[1]);
  for (let j = 0; j < dim[1]; j++) {
    array[i][j] = 1 + i + j;
  }
}
for (let i = 0; i < dim[0]; i++) {
  console.log("[ " + array[i].join(", ") + " ]");
}
