// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { crypto } from "jsr:@std/crypto@1.0.3";
import { encodeHex } from "jsr:@std/encoding@1.0.5/hex";

/**
 * Generates an MD5 hash using the JSR Standard Library.
 * This bypasses the "Unrecognized algorithm" error by using a JS/WASM fallback.
 */
export async function generateMD5(text: string): Promise<string> {
  const data = new TextEncoder().encode(text);
  const hashBuffer = await crypto.subtle.digest("MD5", data);
  return encodeHex(hashBuffer);
}

// --- Immediate Execution ---
const input = "Hello, World!";
const result = await generateMD5(input);

printResults(input, result);

function printResults(original: string, hashed: string) {
  console.log(`Original Text: ${original}`);
  console.log(`MD5 Hash:      ${hashed}`);
}
