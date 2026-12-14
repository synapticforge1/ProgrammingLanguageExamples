// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function replace(input: string, key: i32): string {
  let out = "";
  for (let i = 0; i < input.length; i++) {
    const c = input.charCodeAt(i);
    if (c >= 97 && c <= 122) {
      out += String.fromCharCode((c + key + 26 - 97) % 26 + 97);
    } else if (c >= 65 && c <= 90) {
      out += String.fromCharCode((c + key + 26 - 65) % 26 + 65);
    } else {
      out += String.fromCharCode(c);
    }
  }
  return out;
}

// The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
console.log(replace("HI", 2));
console.log(replace("HI", 20));

const str = "The quick brown fox jumped over the lazy dogs";
const encoded = replace(str, 11);
const decoded = replace(encoded, -11);

console.log(str);
console.log(encoded);
console.log(decoded);
