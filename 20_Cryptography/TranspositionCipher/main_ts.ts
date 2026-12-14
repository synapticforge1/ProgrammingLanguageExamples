// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Existing TypeScript version from this collection (written before the 18-language conversion).
/**
 * Columnar Transposition Cipher - Deno (TypeScript)
 */

function encryptTransposition(key: number, message: string): string {
    // Remove spaces and prepare the grid
    const cleanMessage = message.replace(/\s/g, "");
    const columns = key;
    const rows = Math.ceil(cleanMessage.length / columns);
    
    // Pad with 'X' to fill the grid perfectly
    const paddedMessage = cleanMessage.padEnd(rows * columns, 'X');
    
    let ciphertext = "";
    // Read column by column
    for (let col = 0; col < columns; col++) {
        for (let row = 0; row < rows; row++) {
            const index = col + (row * columns);
            ciphertext += paddedMessage[index];
        }
    }
    
    return ciphertext;
}

function decryptTransposition(key: number, ciphertext: string): string {
    const columns = key;
    const rows = Math.ceil(ciphertext.length / columns);
    
    // Create an array to represent the grid
    const plaintextGrid: string[] = new Array(ciphertext.length);
    
    // Fill the grid column by column
    let charIdx = 0;
    for (let col = 0; col < columns; col++) {
        for (let row = 0; row < rows; row++) {
            const index = col + (row * columns);
            if (charIdx < ciphertext.length) {
                plaintextGrid[index] = ciphertext[charIdx];
                charIdx++;
            }
        }
    }
    
    return plaintextGrid.join("");
}

// --- Interactive Test ---
const key = 4;
const original = "MEETMEATTHEPARK";

const encrypted = encryptTransposition(key, original);
const decrypted = decryptTransposition(key, encrypted);

// Including key and original in the output as requested
console.log(`Key:       ${key}`);
console.log(`Original:  ${original}`);
console.log(`Encrypted: ${encrypted}`);
console.log(`Decrypted: ${decrypted}`);
