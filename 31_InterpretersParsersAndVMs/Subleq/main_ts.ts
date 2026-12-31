// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the program is read from rsc/subleqCode.txt (shared by all languages) instead of being embedded; the output is the same.
// rsc/subleqCode.txt: the number of words, then the words (the task's "Hello, world!" machine code)
const memory: number[] = Deno.readTextFileSync("rsc/subleqCode.txt").trim().split(/\s+/).slice(1).map(Number);

function subleq(a: number[]) {
  let i = 0;
  const encoder = new TextEncoder();
  const _decoder = new TextDecoder();

  try {
    while (i >= 0 && i < a.length) {
      const addrA = a[i];
      const addrB = a[i + 1];
      const addrC = a[i + 2];

      if (addrA === -1) {
        // Input: Read one byte from stdin
        const buf = new Uint8Array(1);
        const n = Deno.stdin.readSync(buf);
        a[addrB] = n !== null ? buf[0] : 0;
      } else if (addrB === -1) {
        // Output: Print character at address A
        const char = String.fromCharCode(a[addrA]);
        Deno.stdout.writeSync(encoder.encode(char));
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
