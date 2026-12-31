// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The printer is a Worker (a separate thread); the reader posts it lines and waits for the count it posts back.
import { readFileSync } from "node:fs";

const printerCode = `
let count = 0;
self.onmessage = (e) => {
  if (e.data === null) {
    self.postMessage(count);
    self.close();
  } else {
    console.log(e.data);
    count++;
  }
};
`;

const printer = new Worker(
  URL.createObjectURL(new Blob([printerCode], { type: "text/javascript" })),
  { type: "module" },
);
const printed = new Promise<number>((resolve) => {
  printer.onmessage = (e: MessageEvent) => resolve(e.data);
});

const lines = readFileSync("rsc/input.txt", "utf8").split("\n");
if (lines[lines.length - 1] === "") lines.pop();
for (const line of lines) printer.postMessage(line);
printer.postMessage(null);

console.log(`Printed ${await printed} lines.`);
