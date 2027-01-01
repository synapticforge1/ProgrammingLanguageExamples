// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the program is read from rsc/subleqCode.txt (shared by all languages) instead of being embedded; the output is the same.
// Changed (D92): Node's standard library replaces Deno's.
import { readFileSync, readSync } from "node:fs";
import process from "node:process";

// rsc/subleqCode.txt: the number of words, then the words (the task's "Hello, world!" machine code)
const memory: number[] = readFileSync("rsc/subleqCode.txt", "utf8").trim().split(/\s+/).slice(1).map(Number);

function subleq(a: number[]) {
  let i = 0;

  try {
    while (i >= 0 && i < a.length) {
      const addrA = a[i];
      const addrB = a[i + 1];
      const addrC = a[i + 2];

      if (addrA === -1) {
        // Input: Read one byte from stdin
        const buf = new Uint8Array(1);
        const n = readSync(0, buf);
        a[addrB] = n !== 0 ? buf[0] : 0;
      } else if (addrB === -1) {
        // Output: Print character at address A
        const char = String.fromCharCode(a[addrA]);
        process.stdout.write(char);
      } else {
        // Standard SUBLEQ: B = B - A; if B <= 0 jump to C
        a[addrB] -= a[addrA];
        if (a[addrB] <= 0) {
          i = addrC;
          continue;
        }
      }
      i += 3;
    }
  } catch (_e) {
    console.log("\nabort");
    console.log(a);
  }
}

subleq(memory);
