// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
const text = "Rosetta code";
const data = new TextEncoder().encode(text);

// Generate the hash buffer
const hashBuffer = await crypto.subtle.digest("SHA-256", data);

// Convert buffer to hex string
const hashArray = Array.from(new Uint8Array(hashBuffer));
const hashHex = hashArray
  .map((b) => b.toString(16).padStart(2, "0"))
  .join("");

console.log(hashHex);
// Output: 764faf5c61ac315f1497f9dfa542713965b785e5cc2f707d6468d7d1124cdfcf
