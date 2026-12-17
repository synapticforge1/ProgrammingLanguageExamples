// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class K {}

let x: K | null = null;
if (x === null) {
  console.log("x is None");
} else {
  console.log("x is not None");
}
