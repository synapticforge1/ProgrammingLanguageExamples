// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/**
 * Bifid Cipher Implementation - TypeScript
 */

type Square = string[][];
type Coordinate = [number, number];

function createPolybiusSquare(alphabet: string): Square {
  const size = Math.ceil(Math.sqrt(alphabet.length));
  const square: Square = [];
  for (let i = 0; i < alphabet.length; i += size) {
    square.push(alphabet.slice(i, i + size).split(""));
  }
  return square;
}

function createPolybiusMap(square: Square): Record<string, Coordinate> {
  const map: Record<string, Coordinate> = {};
  square.forEach((row, i) => {
    row.forEach((char, j) => {
      map[char] = [i + 1, j + 1];
    });
  });
  return map;
}

function encrypt(message: string, square: Square): string {
  const map = createPolybiusMap(square);
  const filtered = message.split("").filter(c => map[c]);
  const rows = filtered.map(c => map[c][0]);
  const cols = filtered.map(c => map[c][1]);
  const combined = [...rows, ...cols];
  
  let result = "";
  for (let i = 0; i < combined.length; i += 2) {
    result += square[combined[i] - 1][combined[i + 1] - 1];
  }
  return result;
}

function decrypt(message: string, square: Square): string {
  const map = createPolybiusMap(square);
  const flat = message.split("").filter(c => map[c]).flatMap(c => map[c]);
  const mid = flat.length / 2;
  const rows = flat.slice(0, mid);
  const cols = flat.slice(mid);

  let result = "";
  for (let i = 0; i < rows.length; i++) {
    result += square[rows[i] - 1][cols[i] - 1];
  }
  return result;
}

function normalize(message: string): string {
  return message.toUpperCase().replace(/J/g, "I");
}

function main() {
  const TYPICAL = createPolybiusSquare("ABCDEFGHIKLMNOPQRSTUVWXYZ");
  const EXAMPLE = createPolybiusSquare("BGWKZQPNDSIOAXEFCLUMTHYVR");

  const testCases: [string, Square][] = [
    ["ATTACKATDAWN", TYPICAL],
    ["FLEEATONCE", EXAMPLE],
    ["FLEEATONCE", TYPICAL],
    [
      normalize("The invasion will start on the first of January"),
      createPolybiusSquare("PLAYFIREXMBCDGHKNOQSTUVWZ"),
    ],
    [
      "The invasion will start on the first of January".toUpperCase(),
      createPolybiusSquare("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"),
    ],
  ];

  testCases.forEach(([message, square]) => {
    // Mimic Python pprint output
    console.log("(" + square.map(row => 
        "(" + row.map(c => `'${c}'`).join(", ") + (row.length === 1 ? "," : "") + ")"
    ).join(",\n ") + ")");
    
    const encrypted = encrypt(message, square);
    console.log(`Message  : ${message}`);
    console.log(`Encrypted: ${encrypted}`);
    console.log(`Decrypted: ${decrypt(encrypted, square)}`);
    console.log("");
  });
}

main();