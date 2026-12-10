// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sortDisjointSublist(data: i32[], indices: i32[]): void {
  // Sort the indices, then sort the values found at those indices
  const sortedIndices: i32[] = indices.slice().sort((a: i32, b: i32): i32 => a - b);
  const sortedValues: i32[] = [];
  for (let k = 0; k < sortedIndices.length; k++) sortedValues.push(data[sortedIndices[k]]);
  sortedValues.sort((a: i32, b: i32): i32 => a - b);

  // Reassign the sorted values back to the original indices
  for (let k = 0; k < sortedIndices.length; k++) data[sortedIndices[k]] = sortedValues[k];
}

const d: i32[] = [7, 6, 5, 4, 3, 2, 1, 0];
sortDisjointSublist(d, [6, 1, 7]);
console.log("[" + d.join(", ") + "]");
