// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const nums: number[] = [2, 4, 3, 1, 2];
console.log(nums.join(" "));
nums.sort((a, b) => a - b);
console.log(nums.join(" "));
