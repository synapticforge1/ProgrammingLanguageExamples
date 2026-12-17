// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const args = process.argv;
for (let i = 1; i < args.length; i++) {
  console.log("argument #" + (i - 1).toString() + " is " + args[i]);
}
