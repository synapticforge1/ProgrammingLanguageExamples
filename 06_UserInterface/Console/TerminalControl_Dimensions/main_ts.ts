// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_js.js (Rosetta Code has no TypeScript solution; the old main_ts.ts held an unrelated Ackermann program). Task text: GFDL 1.3. See ATTRIBUTION.md.
let columns = 80; // fallback when stdout is not a console (D65)
let rows = 25;
if (Deno.stdout.isTerminal()) {
  const size = Deno.consoleSize();
  columns = size.columns;
  rows = size.rows;
}
console.log(`(${columns}, ${rows})`);
