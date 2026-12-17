// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Prints the frames of new Error().stack (V8 format) with the machine path reduced to the base file name.
function inner(): void {
  const lines = new Error().stack!.split("\n").slice(1); // drop the "Error" line
  for (const line of lines) console.log(line.replace(/\(.*[\/\\]([^\/\\]+)\)/, "($1)").replace(/at .*[\/\\]/, "at "));
}
function middle(): void { inner(); }
function outer(): void { middle(); }
outer();
