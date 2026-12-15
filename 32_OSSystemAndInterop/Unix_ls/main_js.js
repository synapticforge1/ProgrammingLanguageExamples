// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const { readdirSync } = require("fs");

// default sort() compares UTF-16 code units: ordinal order for these ASCII names
console.log(readdirSync(".").sort().join("\n"));
