// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { readdirSync } from "node:fs";

const names = readdirSync(".");
// default sort() compares UTF-16 code units: ordinal order for these ASCII names
names.sort();
console.log(names.join("\n"));
