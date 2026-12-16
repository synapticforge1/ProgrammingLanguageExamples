// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_js.js (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Interactive session (D54):
//    $ deno repl
//    > function f(a: string, b: string, sep: string): string { return a + sep + sep + b }
//    undefined
//    > f("Rosetta", "Code", ":")
//    "Rosetta::Code"
// This program runs the same definition and call as a file.

function f(a: string, b: string, sep: string): string {
  return a + sep + sep + b;
}

console.log(f("Rosetta", "Code", ":"));
