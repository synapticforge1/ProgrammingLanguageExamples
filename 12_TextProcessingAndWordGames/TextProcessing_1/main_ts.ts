// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { existsSync } from "node:fs";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";

// toFixed rounds an exact tie (such as 1.0625) up; Python, C and the expected output round it to even.
function f3(value: number): string {
  const n = value * 2000;
  if (Number.isInteger(n) && n % 2 === 1 && n % 125 === 0 && n / 2000 === value) {
    let m = (n - 1) / 2;
    if (m % 2 === 1) m++;
    return (m / 1000).toFixed(3);
  }
  return value.toFixed(3);
}

const __dirname = dirname(fileURLToPath(import.meta.url));
const filePath = join(__dirname, "rsc/readings.txt");

if (!existsSync(filePath)) {
  console.error(`Error: ${filePath} not found.`);
  process.exit(1);
}

const content = await readFile(filePath, "utf8");
const lines = content.split(/\r?\n/);
const rx = /\s+/;

let grandTotal = 0.0;
let readingsCount = 0;
let maxRun = -1;
let run = 0;
let finishLine = "";

for (const line of lines) {
  if (!line.trim()) continue;

  const fields = line.trim().split(rx);
  const date = fields[0];

  if (fields.length === 49) {
    let accept = 0;
    let total = 0.0;

    for (let i = 1; i < fields.length; i += 2) {
      const val = parseFloat(fields[i]);
      const flag = parseInt(fields[i + 1]);

      if (flag >= 1) {
        accept++;
        total += val;
        if (run > maxRun) {
          maxRun = run;
          finishLine = date;
        }
        run = 0;
      } else {
        run++;
      }
    }

    grandTotal += total;
    readingsCount += accept;

    const reject = 24 - accept;
    const avg = accept > 0 ? total / accept : 0;

    // Formatting matches the Python output style
    console.log(
      `Line:  ${date}  Reject: ${reject.toString().padStart(2)}  ` +
      `Accept: ${accept.toString().padStart(2)}  ` +
      `Line_tot: ${f3(total).padStart(7)}  ` +
      `Line_avg: ${f3(avg).padStart(7)}`
    );
  } else {
    console.log(`Line:  ${date} does not have 49 fields and has been ignored`);
  }
}

if (run > maxRun) {
    // @ts-ignore
  maxRun = run;
  finishLine = lines.filter((l: string) => l.trim()).pop()!.trim().split(rx)[0];
}

const average = readingsCount > 0 ? grandTotal / readingsCount : 0;

console.log(`\nFile     = readings.txt`);
console.log(`Total    = ${f3(grandTotal)}`);
console.log(`Readings = ${readingsCount}`);
console.log(`Average  = ${f3(average)}`);
console.log(`\nMaximum run of ${maxRun} consecutive false readings`);
console.log(`ends at line starting with date: ${finishLine}`);