// main.ts
const PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// Generate a random key by shuffling the printable characters
const EXAMPLE_KEY = PRINTABLE.split('')
  .sort(() => Math.random() - 0.5)
  .join('');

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