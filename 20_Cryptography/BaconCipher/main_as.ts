// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Maps successively from 'a' to 'z' plus ' ' (index 26) to denote any non-letter.
const codes: Array<string> = [
  "AAAAA", "AAAAB", "AAABA", "AAABB", "AABAA",
  "AABAB", "AABBA", "AABBB", "ABAAA", "ABAAB",
  "ABABA", "ABABB", "ABBAA", "ABBAB", "ABBBA",
  "ABBBB", "BAAAA", "BAAAB", "BAABA", "BAABB",
  "BABAA", "BABAB", "BABBA", "BABBB", "BBAAA",
  "BBAAB", "BBBAA",
];

function getCode(c: i32): string {
  if (c >= 97 && c <= 122) return codes[c - 97];
  return codes[26];
}

function toLowerCode(c: i32): i32 {
  if (c >= 65 && c <= 90) return c + 32;
  return c;
}

function encode(plainText: string, message: string): string {
  let et = "";
  for (let i = 0; i < plainText.length; i++) {
    et += getCode(toLowerCode(plainText.charCodeAt(i)));
  }
  let out = "";
  let count = 0;
  for (let i = 0; i < message.length; i++) {
    const c = toLowerCode(message.charCodeAt(i)); // 'A's to be in lower case, 'B's in upper case
    if (c >= 97 && c <= 122) {
      if (et.charCodeAt(count) == 65) out += String.fromCharCode(c);
      else out += String.fromCharCode(c - 32); // upper case equivalent
      count++;
      if (count == et.length) break;
    } else {
      out += String.fromCharCode(c);
    }
  }
  return out;
}

function decode(message: string): string {
  let et = "";
  for (let i = 0; i < message.length; i++) {
    const c = message.charCodeAt(i);
    if (c >= 97 && c <= 122) et += "A";
    else if (c >= 65 && c <= 90) et += "B";
  }
  let out = "";
  for (let i = 0; i + 5 <= et.length; i += 5) {
    const quintet = et.substring(i, i + 5);
    for (let k = 0; k < 27; k++) {
      if (codes[k] == quintet) {
        out += k == 26 ? " " : String.fromCharCode(97 + k);
        break;
      }
    }
  }
  return out;
}

const plainText = "the quick brown fox jumps over the lazy dog";
const message = "bacon's cipher is a method of steganography created by francis bacon. " +
  "this task is to implement a program for encryption and decryption of " +
  "plaintext using the simple alphabet of the baconian cipher or some " +
  "other kind of representation of this alphabet (make anything signify anything). " +
  "the baconian alphabet may optionally be extended to encode all lower " +
  "case characters individually and/or adding a few punctuation characters " +
  "such as the space.";
const cipherText = encode(plainText, message);
console.log("Cipher text ->\n" + cipherText);
const decodedText = decode(cipherText);
console.log("\nHidden text ->\n" + decodedText);
