// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main() {
        const dim: number[] = [4, 5];
        const array: number[][] = Array(dim[0]).fill(null).map(() => Array(dim[1]).fill(0));
        array.forEach((row, i) => {
            row.forEach((_, j) => {
                row[j] = 1 + i + j;
            });
        });
        array.forEach(row => console.log(row));
})();
