// @ts-ignore
import { join, fromFileUrl, dirname } from "jsr:@std/path";
// @ts-ignore
import { existsSync } from "jsr:@std/fs";

const __dirname = dirname(fromFileUrl(import.meta.url));
const filePath = join(__dirname, "/rsc/readings.txt");

if (!existsSync(filePath)) {
  console.error(`Error: ${filePath} not found.`);
  // @ts-ignore
  Deno.exit(1);
}

// @ts-ignore
const content = await Deno.readTextFile(filePath);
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
      `Line_tot: ${total.toFixed(3).padStart(7)}  ` +
      `Line_avg: ${avg.toFixed(3).padStart(7)}`
    );
  } else {
    console.log(`Line:  ${date} does not have 49 fields and has been ignored`);
  }
}

if (run > maxRun) {
    // @ts-ignore
  max_run = run;
  finishLine = lines[lines.length - 1].split(rx)[0];
}

const average = readingsCount > 0 ? grandTotal / readingsCount : 0;

console.log(`\nFile     = readings.txt`);
console.log(`Total    = ${grandTotal.toFixed(3)}`);
console.log(`Readings = ${readingsCount}`);
console.log(`Average  = ${average.toFixed(3)}`);
console.log(`\nMaximum run of ${maxRun} consecutive false readings`);
console.log(`ends at line starting with date: ${finishLine}`);