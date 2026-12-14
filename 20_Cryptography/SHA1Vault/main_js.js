// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_ts.ts.
const crypto = require("crypto");

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
function sha1Xor(data, key) {
  const mask = crypto.createHash("sha1").update(key).digest();
  return Buffer.from(data.map((byte, i) => byte ^ mask[i % mask.length]));
}

const text = "Default Secret Message";
const key = "standard-key";
const enc = sha1Xor(Buffer.from(text, "utf8"), key);
const dec = sha1Xor(enc, key);
console.log(`Message:   ${text}`);
console.log(`Encrypted: ${enc.toString("hex")}`);
console.log(`Decrypted: ${dec.toString("utf8")}`);
