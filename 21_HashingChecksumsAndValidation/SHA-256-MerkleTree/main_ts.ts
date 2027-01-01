// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { createReadStream } from "node:fs";
import { parseArgs } from "node:util";

const { values, positionals } = parseArgs({
  options: { "block-size": { type: "string", default: "1024" } },
  allowPositionals: true,
});

const filename = positionals[0] ?? "rsc/title.png"; // no argument: the task's image
const blockSize = Number(values["block-size"]);

async function main() {
  const source = createReadStream(filename, { highWaterMark: blockSize });

  const stack: [number, Uint8Array][] = [];

  for await (const block of source) {
    const hashBuffer = await crypto.subtle.digest("SHA-256", block);
    const hash = new Uint8Array(hashBuffer);
    stack.push([0, hash]);

    while (stack.length >= 2 && stack[stack.length - 2][0] === stack[stack.length - 1][0]) {
      const b = stack.pop()!;
      const a = stack.pop()!;
      const level = a[0];
      
      const combined = new Uint8Array(a[1].length + b[1].length);
      combined.set(a[1]);
      combined.set(b[1], a[1].length);
      
      const newHashBuffer = await crypto.subtle.digest("SHA-256", combined.buffer as ArrayBuffer);
      const newHash = new Uint8Array(newHashBuffer);
      stack.push([level + 1, newHash]);
    }
  }

  while (stack.length > 1) {
    const b = stack.pop()!;
    const a = stack.pop()!;
    const combined = new Uint8Array(a[1].length + b[1].length);
    combined.set(a[1]);
    combined.set(b[1], a[1].length);
    
    const newHashBuffer = await crypto.subtle.digest("SHA-256", combined.buffer as ArrayBuffer);
    const newHash = new Uint8Array(newHashBuffer);
    stack.push([Math.max(a[0], b[0]) + 1, newHash]);
  }

  if (stack.length > 0) {
    console.log(
      Array.from(stack[0][1])
        .map((b) => b.toString(16).padStart(2, "0"))
        .join("")
    );
  }
}

main();
