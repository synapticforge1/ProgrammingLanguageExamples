// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_ts.ts. Needs no data files. No threads under WASI (none are used).
function encryptTransposition(key: i32, message: string): string {
  let padded = "";
  for (let i = 0; i < message.length; i++) {
    const c = message.charAt(i);
    if (c != " ") padded += c;
  }
  const rows = (padded.length + key - 1) / key;
  while (padded.length < rows * key) padded += "X";
  let ciphertext = "";
  for (let col = 0; col < key; col++) {
    for (let row = 0; row < rows; row++) {
      ciphertext += padded.charAt(col + row * key);
    }
  }
  return ciphertext;
}

function decryptTransposition(key: i32, ciphertext: string): string {
  const n = ciphertext.length;
  const rows = (n + key - 1) / key;
  const grid = new Array<string>(n);
  for (let i = 0; i < n; i++) grid[i] = " ";
  let idx = 0;
  for (let col = 0; col < key; col++) {
    for (let row = 0; row < rows; row++) {
      const index = col + row * key;
      if (idx < n) {
        grid[index] = ciphertext.charAt(idx);
        idx++;
      }
    }
  }
  return grid.join("");
}

const key: i32 = 4;
const original = "MEETMEATTHEPARK";
const encrypted = encryptTransposition(key, original);
const decrypted = decryptTransposition(key, encrypted);
console.log("Key:       " + key.toString());
console.log("Original:  " + original);
console.log("Encrypted: " + encrypted);
console.log("Decrypted: " + decrypted);
