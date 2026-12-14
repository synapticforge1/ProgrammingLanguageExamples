// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
function encryptTransposition(key, message) {
  const clean = message.replace(/\s/g, "");
  const rows = Math.ceil(clean.length / key);
  const padded = clean.padEnd(rows * key, "X");
  let ciphertext = "";
  for (let col = 0; col < key; col++) {
    for (let row = 0; row < rows; row++) {
      ciphertext += padded[col + row * key];
    }
  }
  return ciphertext;
}

function decryptTransposition(key, ciphertext) {
  const rows = Math.ceil(ciphertext.length / key);
  const grid = new Array(ciphertext.length);
  let idx = 0;
  for (let col = 0; col < key; col++) {
    for (let row = 0; row < rows; row++) {
      const index = col + row * key;
      if (idx < ciphertext.length) grid[index] = ciphertext[idx++];
    }
  }
  return grid.join("");
}

const key = 4;
const original = "MEETMEATTHEPARK";
const encrypted = encryptTransposition(key, original);
const decrypted = decryptTransposition(key, encrypted);
console.log(`Key:       ${key}`);
console.log(`Original:  ${original}`);
console.log(`Encrypted: ${encrypted}`);
console.log(`Decrypted: ${decrypted}`);
