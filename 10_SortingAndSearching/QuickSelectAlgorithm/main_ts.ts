// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/**
 * Quickselect implementation in TypeScript for Deno
 */

function partition(vector: number[], left: number, right: number, pivotIndex: number): number {
  const pivotValue = vector[pivotIndex];
  // Swap pivot to the end
  [vector[pivotIndex], vector[right]] = [vector[right], vector[pivotIndex]];
  
  let storeIndex = left;
  for (let i = left; i < right; i++) {
    if (vector[i] < pivotValue) {
      [vector[storeIndex], vector[i]] = [vector[i], vector[storeIndex]];
      storeIndex++;
    }
  }
  // Move pivot to its final place
  [vector[right], vector[storeIndex]] = [vector[storeIndex], vector[right]];
  return storeIndex;
}

function select(vector: number[], k: number, left = 0, right?: number): number {
  let r = right ?? vector.length - 1;
  let l = left;

  while (true) {
    if (l === r) return vector[l];

    const pivotIndex = Math.floor(Math.random() * (r - l + 1)) + l;
    const pivotNewIndex = partition(vector, l, r, pivotIndex);
    const pivotDist = pivotNewIndex - l;

    if (pivotDist === k) {
      return vector[pivotNewIndex];
    } else if (k < pivotDist) {
      r = pivotNewIndex - 1;
    } else {
      k -= pivotDist + 1;
      l = pivotNewIndex + 1;
    }
  }
}

// Main execution
const v = [9, 8, 7, 6, 5, 0, 1, 2, 3, 4];
const results = Array.from({ length: 10 }, (_, i) => select([...v], i));
console.log(`[${results.join(", ")}]`);