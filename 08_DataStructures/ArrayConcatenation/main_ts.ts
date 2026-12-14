// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function concatenateArrays(x: number[], y: number[]): number[] {
    return [...x, ...y];
}

(function main() {
    const a_vec: number[] = [1, 2, 3, 4, 5];
    const b_vec: number[] = Array(5).fill(6);
    const c_vec: number[] = concatenateArrays(a_vec, b_vec);
    console.log(`[${a_vec.join(", ")}] ~ [${b_vec.join(", ")}] => [${c_vec.join(", ")}]`);
})();