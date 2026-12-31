// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): added the empty vector (the task requires 0 for it) as a fourth line.
(function main(): void {
        console.log([1, 2, 3, 4, 5].reduce((sum, x) => sum + x * x, 0));
        // or
        console.log([1, 2, 3, 4, 5].reduce((sum, x) => sum + Math.pow(x, 2), 0));
        // or
        console.log([1, 2, 3, 4, 5].reduce((sum, x) => sum + Math.pow(x, 2), 0));
        // the task: a zero-length vector gives 0
        console.log(([] as number[]).reduce((sum, x) => sum + x * x, 0));
})()
