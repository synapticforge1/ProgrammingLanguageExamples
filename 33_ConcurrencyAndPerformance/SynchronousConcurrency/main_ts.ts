// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The printer is a Worker (a separate thread); the reader posts it lines and waits for the count it posts back.
import { readFileSync } from "node:fs";
import { Worker } from "node:worker_threads";

// writeSync, because console.log in a worker passes through the main thread and could print after the last line
const printerCode = `
const { writeSync } = require("node:fs");
const { parentPort } = require("node:worker_threads");
let count = 0;
parentPort.on("message", (line) => {
  if (line === null) {
    parentPort.postMessage(count);
    parentPort.close();
  } else {
    writeSync(1, line + "\\n");
    count++;
  }
});
`;

const printer = new Worker(printerCode, { eval: true });
const printed = new Promise<number>((resolve) => printer.on("message", resolve));

const lines = readFileSync("rsc/input.txt", "utf8").split("\n");
if (lines[lines.length - 1] === "") lines.pop();
for (const line of lines) printer.postMessage(line);
printer.postMessage(null);

console.log(`Printed ${await printed} lines.`);
