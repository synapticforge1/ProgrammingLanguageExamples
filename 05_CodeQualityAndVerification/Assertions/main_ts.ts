// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
const x: number = 42;
console.assert(x === 42, "Assertion failed: x === 42");
console.log("Assertion passed: the value is 42");
// console.assert(x === 5, "Assertion failed: x === 5");  -> prints "Assertion failed" to stderr (does not stop)
