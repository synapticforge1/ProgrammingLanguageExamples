// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The square is kept as its alphabet string: row = index / n, column = index % n.

// Index of ch in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
function find(ch: string, alphabet: string, n: i32): i32 {
  const c = n == 5 && ch == "J" ? "I" : ch;
  return alphabet.indexOf(c);
}

// Letters that are not in the square (spaces) are ignored.
function positions(text: string, alphabet: string, n: i32): Array<i32> {
  const result = new Array<i32>();
  for (let i = 0; i < text.length; i++) {
    const index = find(text.charAt(i), alphabet, n);
    if (index >= 0) result.push(index);
  }
  return result;
}

function encrypt(message: string, alphabet: string, n: i32): string {
  const idx = positions(message, alphabet, n);
  const combined = new Array<i32>();
  for (let i = 0; i < idx.length; i++) combined.push(idx[i] / n);
  for (let i = 0; i < idx.length; i++) combined.push(idx[i] % n);
  let result = "";
  for (let i = 0; i + 1 < combined.length; i += 2) {
    result += alphabet.charAt(combined[i] * n + combined[i + 1]);
  }
  return result;
}

function decrypt(message: string, alphabet: string, n: i32): string {
  const idx = positions(message, alphabet, n);
  const flat = new Array<i32>();
  for (let i = 0; i < idx.length; i++) {
    flat.push(idx[i] / n);
    flat.push(idx[i] % n);
  }
  const mid = flat.length / 2;
  let result = "";
  for (let i = 0; i < mid; i++) {
    result += alphabet.charAt(flat[i] * n + flat[mid + i]);
  }
  return result;
}

// Prints the square the way Python's pprint prints a tuple of tuples.
function display(alphabet: string, n: i32): void {
  for (let r = 0; r < n; r++) {
    let line = r == 0 ? "((" : " (";
    for (let c = 0; c < n; c++) {
      if (c > 0) line += ", ";
      line += "'" + alphabet.charAt(r * n + c) + "'";
    }
    line += r == n - 1 ? "))" : "),";
    console.log(line);
  }
}

function runTest(message: string, alphabet: string, n: i32): void {
  display(alphabet, n);
  console.log("Message  : " + message);
  const encrypted = encrypt(message, alphabet, n);
  console.log("Encrypted: " + encrypted);
  console.log("Decrypted: " + decrypt(encrypted, alphabet, n));
  console.log("");
}

const upper = "THE INVASION WILL START ON THE FIRST OF JANUARY";
const noJ = "THE INVASION WILL START ON THE FIRST OF IANUARY";
runTest("ATTACKATDAWN", "ABCDEFGHIKLMNOPQRSTUVWXYZ", 5);
runTest("FLEEATONCE", "BGWKZQPNDSIOAXEFCLUMTHYVR", 5);
runTest("FLEEATONCE", "ABCDEFGHIKLMNOPQRSTUVWXYZ", 5);
runTest(noJ, "PLAYFIREXMBCDGHKNOQSTUVWZ", 5);
runTest(upper, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", 6);
