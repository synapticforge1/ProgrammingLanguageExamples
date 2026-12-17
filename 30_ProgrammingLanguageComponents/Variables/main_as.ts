// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript is statically typed (no union types): example1 cannot refer to a string later, so a second variable holds "goodbye".
const example1: i32 = 3;
const example2: f64 = 3.0;
const example3: bool = true;
const example4: string = "hello";
console.log(example1.toString() + " " + example2.toString() + " " + (example3 ? "True" : "False") + " " + example4);

const example1Text: string = "goodbye";
console.log(example1Text + " " + example2.toString() + " " + (example3 ? "True" : "False") + " " + example4);
