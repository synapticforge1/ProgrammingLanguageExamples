// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D18): the random key is now a fixed shuffle made with the minstd generator (start 1, state = state * 48271 mod 2147483647).
const PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// Generate the key by shuffling the printable characters with minstd
function minstdShuffle(s: string): string {
  const chars = s.split('');
  let state = 1;
  for (let i = chars.length - 1; i > 0; i--) {
    state = (state * 48271) % 2147483647;
    const j = state % (i + 1);
    [chars[i], chars[j]] = [chars[j], chars[i]];
  }
  return chars.join('');
}

const EXAMPLE_KEY = minstdShuffle(PRINTABLE);

function encode(plaintext: string, key: string): string {
  return plaintext.split('')
    .map(char => key[PRINTABLE.indexOf(char)])
    .join('');
}

function decode(ciphertext: string, key: string): string {
  return ciphertext.split('')
    .map(char => PRINTABLE[key.indexOf(char)])
    .join('');
}

const original = "A simple example.";
const encoded = encode(original, EXAMPLE_KEY);
const decoded = decode(encoded, EXAMPLE_KEY);

console.log(`The original is: ${original}`);
console.log(`Encoding it with the key: ${EXAMPLE_KEY}`);
console.log(`Gives: ${encoded}`);
console.log(`Decoding it by the same key gives: ${decoded}`);
