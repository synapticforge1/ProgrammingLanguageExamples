// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
let columns = 80; // fallback when stdout is not a console (D65)
let rows = 25;
if (process.stdout.isTTY) {
  columns = process.stdout.columns;
  rows = process.stdout.rows;
}
console.log(`(${columns}, ${rows})`);
