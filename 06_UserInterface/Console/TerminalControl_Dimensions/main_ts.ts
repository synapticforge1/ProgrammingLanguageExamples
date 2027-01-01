// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Written for this collection from the task text (Rosetta Code has no TypeScript solution; the old main_ts.ts held an unrelated Ackermann program). Task text: GFDL 1.3. See ATTRIBUTION.md.
import process from "node:process";

let columns = 80; // fallback when stdout is not a console (D65)
let rows = 25;
if (process.stdout.isTTY) {
  columns = process.stdout.columns;
  rows = process.stdout.rows;
}
console.log(`(${columns}, ${rows})`);
