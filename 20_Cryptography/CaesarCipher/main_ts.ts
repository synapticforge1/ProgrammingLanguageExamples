// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code TypeScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function replace(input: string, key: number) : string {
   return input.replace(/([a-z])/g, 
      ($1) => String.fromCharCode(($1.charCodeAt(0) + key + 26 - 97) % 26 + 97)
      ).replace(/([A-Z])/g, 
      ($1) => String.fromCharCode(($1.charCodeAt(0) + key + 26 - 65) % 26 + 65));
}

// The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
console.log(replace('HI', 2));
console.log(replace('HI', 20));

// test
var str = 'The quick brown fox jumped over the lazy dogs';
var encoded = replace(str, 11);
var decoded = replace(encoded, -11);

console.log(str);
console.log(encoded);
console.log(decoded);
