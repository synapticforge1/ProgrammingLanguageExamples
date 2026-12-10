// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
const crypto = require('crypto');

function mine(text, difficulty, startNonce, stepBy, limit) {
  let nonce = startNonce;
  while (nonce < limit) {
    // Create the input string: "Rosetta code" + nonce
    const input = `${text}${nonce}`;

    // Double SHA-256: the second hash is of the raw bytes of the first
    const firstPass = crypto.createHash('sha256').update(input).digest();
    const finalHash = crypto.createHash('sha256').update(firstPass).digest('hex');

    if (finalHash.startsWith(difficulty)) {
      return nonce;
    }

    nonce += stepBy;
  }
  return null;
}

function main() {
  const text = 'Rosetta code';
  const difficulty = '000000';
  const rangeLimit = 13000000;

  // PASS 1: EVEN
  console.log('Starting PASS 1: Even numbers only...');
  let result = mine(text, difficulty, 0, 2, rangeLimit);
  if (result !== null) {
    console.log(`Success! Found in Even Pass. Nonce: ${result}`);
    return;
  }

  // PASS 2: ODD
  console.log('Even Pass failed. Starting PASS 2: Odd numbers only...');
  result = mine(text, difficulty, 1, 2, rangeLimit);
  if (result !== null) {
    console.log(`Success! Found in Odd Pass. Nonce: ${result}`);
    return;
  }

  console.log(`No hash found within the range 0-${rangeLimit}`);
}

main();
