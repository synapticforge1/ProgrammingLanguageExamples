// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no working RegExp: this is a small hand-written matcher for exactly the two patterns used,
// "string$" (literal suffix) and " a " (literal text), not a regular expression engine.
let str: string = "This is a string";

if (str.endsWith("string")) {
  console.log("Ends with string.");
}

const so: i32 = str.indexOf(" a ");
if (so >= 0) {
  str = str.substring(0, so) + " another " + str.substring(so + 3);
}
console.log(str);
