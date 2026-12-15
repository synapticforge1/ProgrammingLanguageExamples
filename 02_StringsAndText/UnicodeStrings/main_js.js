// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
const u = "abcdé";
// the spread operator splits by code point (u.at(-1) would give a UTF-16 unit)
console.log([...u].at(-1).codePointAt(0));
