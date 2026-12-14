// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.

// Coordinate class (equivalent to koord struct in Go)
class Coord {
  constructor(x, y) {
    this.x = x;
    this.y = y;
  }
}

// Split the alphabet into rows and build the encryption and decryption maps
function squareToMaps(alphabet) {
  const size = Math.ceil(Math.sqrt(alphabet.length));
  const square = [];
  for (let i = 0; i < alphabet.length; i += size) {
    square.push(alphabet.slice(i, i + size).split(""));
  }
  const encryptMap = new Map();
  const decryptMap = new Map();

  for (let x = 0; x < square.length; x++) {
    for (let y = 0; y < square[x].length; y++) {
      const value = square[x][y];
      encryptMap.set(value, new Coord(x, y));
      // JavaScript Maps can't use objects as keys directly, so convert to string
      decryptMap.set(`${x},${y}`, value);
    }
  }
  return { square, encryptMap, decryptMap };
}

// Remove spaces and every character that is not in the square
function removeSpace(text, encryptMap) {
  let result = "";
  for (const char of text) {
    if (encryptMap.has(char)) {
      result += char;
    }
  }
  return result;
}

function encrypt(text, encryptMap, decryptMap) {
  text = removeSpace(text, encryptMap);
  const row0 = [];
  const row1 = [];
  for (const char of text) {
    const coord = encryptMap.get(char);
    row0.push(coord.x);
    row1.push(coord.y);
  }
  const combined = [...row0, ...row1];
  let result = "";
  for (let i = 0; i < combined.length; i += 2) {
    result += decryptMap.get(`${combined[i]},${combined[i + 1]}`);
  }
  return result;
}

function decrypt(text, encryptMap, decryptMap) {
  text = removeSpace(text, encryptMap);
  const flatCoords = [];
  for (const char of text) {
    const coord = encryptMap.get(char);
    flatCoords.push(coord.x);
    flatCoords.push(coord.y);
  }
  const half = Math.floor(flatCoords.length / 2);
  const firstHalf = flatCoords.slice(0, half);
  const secondHalf = flatCoords.slice(half);
  let result = "";
  for (let i = 0; i < firstHalf.length; i++) {
    result += decryptMap.get(`${firstHalf[i]},${secondHalf[i]}`);
  }
  return result;
}

function normalize(message) {
  return message.toUpperCase().replace(/J/g, "I");
}

// Print the square the way Python's pprint prints a tuple of tuples
function display(square) {
  console.log(
    "(" + square.map((row) => "(" + row.map((c) => `'${c}'`).join(", ") + ")").join(",\n ") + ")"
  );
}

function runTest(message, alphabet) {
  const { square, encryptMap, decryptMap } = squareToMaps(alphabet);
  display(square);
  console.log("Message  : " + message);
  const encrypted = encrypt(message, encryptMap, decryptMap);
  console.log("Encrypted: " + encrypted);
  console.log("Decrypted: " + decrypt(encrypted, encryptMap, decryptMap));
  console.log("");
}

const text = "The invasion will start on the first of January";
runTest("ATTACKATDAWN", "ABCDEFGHIKLMNOPQRSTUVWXYZ");
runTest("FLEEATONCE", "BGWKZQPNDSIOAXEFCLUMTHYVR");
runTest("FLEEATONCE", "ABCDEFGHIKLMNOPQRSTUVWXYZ");
runTest(normalize(text), "PLAYFIREXMBCDGHKNOQSTUVWZ");
runTest(text.toUpperCase(), "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");
