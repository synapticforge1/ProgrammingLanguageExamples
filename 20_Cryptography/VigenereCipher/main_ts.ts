// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
/**
 * Vigenere encryption and decryption
 */

function* cycle<T>(arr: T[]): Generator<T> {
  while (true) yield* arr;
}

export function encrypt(message: string, key: string): string {
  // Convert to uppercase and strip non-alpha characters
  const cleanMessage = message.toUpperCase().replace(/[^A-Z]/g, "");
  const upperKey = key.toUpperCase();
  const keyCycle = cycle(upperKey.split(""));

  return cleanMessage
    .split("")
    .map((char) => {
      const k = keyCycle.next().value!;
      const code = ((char.charCodeAt(0) + k.charCodeAt(0) - 2 * 65) % 26) + 65;
      return String.fromCharCode(code);
    })
    .join("");
}

export function decrypt(message: string, key: string): string {
  const upperKey = key.toUpperCase();
  const keyCycle = cycle(upperKey.split(""));

  return message
    .split("")
    .map((char) => {
      const k = keyCycle.next().value!;
      // Adding 26 before modulo ensures a positive result for subtraction
      const code = ((char.charCodeAt(0) - k.charCodeAt(0) + 26) % 26) + 65;
      return String.fromCharCode(code);
    })
    .join("");
}

// Demonstration
const text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";
const key = "VIGENERECIPHER";

const encr = encrypt(text, key);
const decr = decrypt(encr, key);

console.log(text);
console.log(`Encrypted: ${encr}`);
console.log(`Decrypted: ${decr}`);