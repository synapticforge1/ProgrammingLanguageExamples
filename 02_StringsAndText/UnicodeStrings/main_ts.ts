// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.ts
const u: string = "abcdé";

// .at(-1) retrieves the last character string
// .codePointAt(0) gets the Unicode value of that character
const codePoint = u.at(-1)?.codePointAt(0);

console.log(codePoint);