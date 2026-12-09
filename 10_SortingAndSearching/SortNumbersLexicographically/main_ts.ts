// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/**
 * Returns the integers from 1 to n (or n to 1 when n < 1) as strings
 * sorted in lexicographical (code unit) order.
 */
function lexOrder(n: number): string[] {
  const first = n < 1 ? n : 1;
  const last = n < 1 ? 1 : n;
  const result: string[] = [];
  for (let i = first; i <= last; i++) {
    result.push(i.toString());
  }
  return result.sort((a, b) => (a < b ? -1 : a > b ? 1 : 0));
}

// Main execution block
console.log("In lexicographical order:\n");
const testCases = [0, 5, 13, 21, -22];

for (const n of testCases) {
  const result = lexOrder(n);
  console.log(`${n.toString().padStart(3)}: [${result.join(", ")}]`);
}
