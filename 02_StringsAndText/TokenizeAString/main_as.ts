// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const text = "Hello,How,Are,You,Today";
const tokens = text.split(",");
console.log(tokens.join("."));
