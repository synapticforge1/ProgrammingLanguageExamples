// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const NO_Q: i32 = 0;
const I_EQUALS_J: i32 = 1;

class Playfair {
  // The 5 x 5 table as 25 letter codes, row by row.
  table: StaticArray<i32> = new StaticArray<i32>(25);
  pfo: i32;

  constructor(keyword: string, pfo: i32) {
    this.pfo = pfo;
    // Build table.
    const used = new StaticArray<bool>(26);
    if (pfo == NO_Q) {
      used[16] = true; // Q used
    } else {
      used[9] = true; // J used
    }
    const alphabet = keyword.toUpperCase() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    let n = 0;
    for (let k = 0; k < alphabet.length && n < 25; k++) {
      const c = alphabet.charCodeAt(k);
      if (c < 65 || c > 90) continue;
      const d = c - 65;
      if (!used[d]) {
        this.table[n] = c;
        used[d] = true;
        n++;
      }
    }
  }

  getCleanText(plainText: string): string {
    const upper = plainText.toUpperCase();
    let clean = "";
    let prev = 0;
    for (let i = 0; i < upper.length; i++) {
      let next = upper.charCodeAt(i);
      if (next < 65 || next > 90 || (next == 81 && this.pfo == NO_Q)) continue;
      if (next == 74 && this.pfo == I_EQUALS_J) next = 73; // J -> I
      if (next == prev) clean += "X";
      clean += String.fromCharCode(next);
      prev = next;
    }
    const len = clean.length;
    if (len % 2 == 1) {
      // Dangling letter at end so add another letter to complete digram.
      clean += clean.charCodeAt(len - 1) != 88 ? "X" : "Z";
    }
    return clean;
  }

  // Index (0..24) of the letter in the table.
  findChar(c: i32): i32 {
    for (let i = 0; i < 25; i++) {
      if (this.table[i] == c) return i;
    }
    return -1;
  }

  // shift is 1 to encode and 4 (that is -1 mod 5) to decode.
  pair(a: i32, b: i32, shift: i32): string {
    const p1 = this.findChar(a);
    const p2 = this.findChar(b);
    const row1 = p1 / 5, col1 = p1 % 5;
    const row2 = p2 / 5, col2 = p2 % 5;
    let x: i32, y: i32;
    if (row1 == row2) {
      x = this.table[row1 * 5 + (col1 + shift) % 5];
      y = this.table[row2 * 5 + (col2 + shift) % 5];
    } else if (col1 == col2) {
      x = this.table[((row1 + shift) % 5) * 5 + col1];
      y = this.table[((row2 + shift) % 5) * 5 + col2];
    } else {
      x = this.table[row1 * 5 + col2];
      y = this.table[row2 * 5 + col1];
    }
    return String.fromCharCode(x) + String.fromCharCode(y);
  }

  encode(plainText: string): string {
    const clean = this.getCleanText(plainText);
    const length = clean.length;
    let cipher = "";
    for (let i = 0; i < length; i += 2) {
      cipher += this.pair(clean.charCodeAt(i), clean.charCodeAt(i + 1), 1);
      if (i < length - 2) cipher += " ";
    }
    return cipher;
  }

  decode(cipherText: string): string {
    const length = cipherText.length;
    let decoded = "";
    // cipherText includes spaces, so step over them.
    for (let i = 0; i < length; i += 3) {
      decoded += this.pair(cipherText.charCodeAt(i), cipherText.charCodeAt(i + 1), 4);
      if (i < length - 3) decoded += " ";
    }
    return decoded;
  }

  printTable(): void {
    console.log("The table to be used is :\n");
    for (let i = 0; i < 5; i++) {
      let line = "";
      for (let j = 0; j < 5; j++) {
        if (j > 0) line += " ";
        line += String.fromCharCode(this.table[i * 5 + j]);
      }
      console.log(line);
    }
  }
}

// Fixed input (the task's example); J = I.
const playfair = new Playfair("Playfair example", I_EQUALS_J);
playfair.printTable();
const encoded = playfair.encode("Hide the gold in...the TREESTUMP!!!");
console.log("\nEncoded text is : " + encoded);
console.log("Decoded text is : " + playfair.decode(encoded));
