// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function encrypt(message: string, key: string): string {
  // Convert to uppercase and strip non-alpha characters
  const text = message.toUpperCase();
  let out = "";
  let j = 0;
  for (let i = 0; i < text.length; i++) {
    const c = text.charCodeAt(i);
    if (c < 65 || c > 90) continue;
    const k = key.charCodeAt(j % key.length);
    out += String.fromCharCode(((c + k - 2 * 65) % 26) + 65);
    j++;
  }
  return out;
}

function decrypt(message: string, key: string): string {
  let out = "";
  for (let i = 0; i < message.length; i++) {
    const c = message.charCodeAt(i);
    const k = key.charCodeAt(i % key.length);
    // Adding 26 before modulo ensures a positive result for subtraction
    out += String.fromCharCode(((c - k + 26) % 26) + 65);
  }
  return out;
}

const text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";
const key = "VIGENERECIPHER";

const encr = encrypt(text, key);
const decr = decrypt(encr, key);

console.log(text);
console.log("Encrypted: " + encr);
console.log("Decrypted: " + decr);
