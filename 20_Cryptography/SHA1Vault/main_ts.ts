// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Existing TypeScript version from this collection (written before the 18-language conversion).
// Changed (D92): Node's standard library replaces Deno's.
import { Buffer } from "node:buffer";
import process from "node:process";

async function sha1Xor(data: Uint8Array, key: string): Promise<Uint8Array> {
  const enc = new TextEncoder();
  const keyHash = new Uint8Array(await crypto.subtle.digest("SHA-1", enc.encode(key)));
  
  return data.map((byte, i) => byte ^ keyHash[i % keyHash.length]);
}

async function runVault(text = "Default Secret Message", key = "standard-key") {
  text = text.trim();
  const enc = new TextEncoder();
  
  const encrypted = await sha1Xor(enc.encode(text), key);
  const hexOut = Buffer.from(encrypted).toString("hex");
  
  const decrypted = await sha1Xor(encrypted, key);
  
  console.log(`Message:   ${text}`);
  console.log(`Encrypted: ${hexOut}`);
  console.log(`Decrypted: ${new TextDecoder().decode(decrypted)}`);
}

const args = process.argv.slice(2).filter(a => a !== "run" && !a.endsWith(".ts"));
await runVault(args.length > 0 ? args.join(" ") : undefined);