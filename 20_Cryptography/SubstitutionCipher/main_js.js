// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
function minstdShuffle(s) {
  const chars = s.split('');
  let state = 1;
  for (let i = chars.length - 1; i > 0; i--) {
    state = (state * 48271) % 2147483647;
    const j = state % (i + 1);
    [chars[i], chars[j]] = [chars[j], chars[i]];
  }
  return chars.join('');
}

const key = minstdShuffle(PRINTABLE);

function encode(s) {
  let result = '';

  for (let i = 0; i < s.length; i++) {
    result += key[PRINTABLE.indexOf(s[i])];
  }

  return result;
}

function decode(s) {
  let result = '';

  for (let i = 0; i < s.length; i++) {
    result += PRINTABLE[key.indexOf(s[i])];
  }

  return result;
}

function main() {
  const original = "A simple example.";
  const enc = encode(original);
  console.log("The original is: " + original);
  console.log("Encoding it with the key: " + key);
  console.log("Gives: " + enc);
  console.log("Decoding it by the same key gives: " + decode(enc));
}

main();
