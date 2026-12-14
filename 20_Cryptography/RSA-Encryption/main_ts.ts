// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D35): rewritten to the Rosetta Code task (fixed key, no crypto library); the library version is in git history.
// BigInt does the big-number work; the message is encoded as one number (its bytes read big-endian).
const n = 9516311845790656153499716760847001433441357n; // p*q = modulus
const e = 65537n;
const d = 5617843187844953170308463622230283376298685n;

function modPow(base: bigint, exp: bigint, mod: bigint): bigint {
  let result = 1n;
  base %= mod;
  while (exp > 0n) {
    if (exp & 1n) result = (result * base) % mod;
    base = (base * base) % mod;
    exp >>= 1n;
  }
  return result;
}

const show = (label: string, value: unknown) => console.log(label.padEnd(24) + " " + value);

const message = "Rosetta Code!";
show("message", message);

const bytes = new TextEncoder().encode(message);
const hex = Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
show("hex data", "b'" + hex + "'");

const plain = BigInt("0x" + hex);
show("plain text integer", plain);
if (plain > n) throw new Error("plain text too large for key");

const encrypted = modPow(plain, e, n);
show("encrypted text integer", encrypted);

const decrypted = modPow(encrypted, d, n);
show("decrypted text integer", decrypted);

let dhex = decrypted.toString(16);
if (dhex.length % 2) dhex = "0" + dhex;
const out = new Uint8Array(dhex.length / 2);
for (let i = 0; i < out.length; i++) out[i] = parseInt(dhex.slice(2 * i, 2 * i + 2), 16);
show("message", new TextDecoder().decode(out));
