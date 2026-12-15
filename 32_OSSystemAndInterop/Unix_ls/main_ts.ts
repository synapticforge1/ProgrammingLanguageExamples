// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const names: string[] = [];
for (const e of Deno.readDirSync(".")) names.push(e.name);
// default sort() compares UTF-16 code units: ordinal order for these ASCII names
names.sort();
console.log(names.join("\n"));
