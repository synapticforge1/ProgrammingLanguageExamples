// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main() {
        const p = Number.POSITIVE_INFINITY; // +∞
        console.log(!Number.isFinite(p)); // true
        console.log(Number.isFinite(p)); // false
        console.log(`${p < 0} ${p > 0}`);  // false true
    
        const n = Number.NEGATIVE_INFINITY; // -∞
        console.log(!Number.isFinite(n)); // true
        console.log(Number.isFinite(n)); // false
        console.log(`${n < 0} ${n > 0}`);  // true false
})();
