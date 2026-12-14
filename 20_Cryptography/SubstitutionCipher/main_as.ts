// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
function minstdShuffle(s: string): string {
  const n = s.length;
  const chars = new Array<i32>(n);
  for (let i = 0; i < n; i++) chars[i] = s.charCodeAt(i);
  let state: i64 = 1;
  for (let i = n - 1; i > 0; i--) {
    state = (state * 48271) % 2147483647;
    const j = <i32>(state % (<i64>i + 1));
    const t = chars[i];
    chars[i] = chars[j];
    chars[j] = t;
  }
  let r = "";
  for (let i = 0; i < n; i++) r += String.fromCharCode(chars[i]);
  return r;
}

function encode(plaintext: string, key: string): string {
  let r = "";
  for (let i = 0; i < plaintext.length; i++) {
    r += key.charAt(PRINTABLE.indexOf(plaintext.charAt(i)));
  }
  return r;
}

function decode(ciphertext: string, key: string): string {
  let r = "";
  for (let i = 0; i < ciphertext.length; i++) {
    r += PRINTABLE.charAt(key.indexOf(ciphertext.charAt(i)));
  }
  return r;
}

const EXAMPLE_KEY = minstdShuffle(PRINTABLE);
const original = "A simple example.";
const encoded = encode(original, EXAMPLE_KEY);
const decoded = decode(encoded, EXAMPLE_KEY);

console.log("The original is: " + original);
console.log("Encoding it with the key: " + EXAMPLE_KEY);
console.log("Gives: " + encoded);
console.log("Decoding it by the same key gives: " + decoded);
