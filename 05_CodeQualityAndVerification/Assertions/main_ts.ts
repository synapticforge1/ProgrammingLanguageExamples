// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if(import.meta.main) {
        const x: number = 42;
        console.assert(x === 42, "Assertion failed: x === 42");
        console.log("Assertion passed: the value is 42");
        // console.assert(x === 5, "Assertion failed: x === 5");  -> prints "Assertion failed" to stderr (does not stop)
}
