// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/**
 * Sorts the values at specified indices in-place, keeping other elements in their original positions.
 */
function sortDisjointSublist(data: number[], indices: number[] | Set<number>): void {
    // Convert indices to a sorted array to ensure we process them in order
    const sortedIndices = Array.from(indices).sort((a, b) => a - b);
    
    // Extract and sort the values found at those indices
    const sortedValues = sortedIndices
        .map(i => data[i])
        .sort((a, b) => a - b);
    
    // Reassign the sorted values back to the original indices
    sortedIndices.forEach((dataIndex, i) => {
        data[dataIndex] = sortedValues[i];
    });
}

// Example usage
const d = [7, 6, 5, 4, 3, 2, 1, 0];
const i = new Set([6, 1, 7]);
sortDisjointSublist(d, i);
console.log("[" + d.join(", ") + "]");
// Output: [7, 0, 5, 4, 3, 2, 1, 6]