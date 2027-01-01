// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { createHash } from "node:crypto";

/** Generates an MD5 hash; Web Crypto (crypto.subtle) has no MD5, node:crypto does. */
export function generateMD5(text: string): string {
  return createHash("md5").update(text, "utf8").digest("hex");
}

// --- Immediate Execution ---
const input = "Hello, World!";
const result = generateMD5(input);

printResults(input, result);

function printResults(original: string, hashed: string) {
  console.log(`Original Text: ${original}`);
  console.log(`MD5 Hash:      ${hashed}`);
}
