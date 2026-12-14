// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The solution's embedding loop was reduced to one loop that stops after the last hidden bit (the page's
// version appended the rest of the cover text and decoded trailing junk).

// Map for encoding characters to Baconian A/B sequences
const codes = {
    'a': "AAAAA", 'b': "AAAAB", 'c': "AAABA", 'd': "AAABB", 'e': "AABAA",
    'f': "AABAB", 'g': "AABBA", 'h': "AABBB", 'i': "ABAAA", 'j': "ABAAB",
    'k': "ABABA", 'l': "ABABB", 'm': "ABBAA", 'n': "ABBAB", 'o': "ABBBA",
    'p': "ABBBB", 'q': "BAAAA", 'r': "BAAAB", 's': "BAABA", 't': "BAABB",
    'u': "BABAA", 'v': "BABAB", 'w': "BABBA", 'x': "BABBB", 'y': "BBAAA",
    'z': "BBAAB",
    ' ': "BBBAA",  // use ' ' to denote any non-letter in the plaintext
};

// Create a reverse map for decoding A/B sequences back to characters
const decodeMap = {};
for (const key in codes) {
    if (codes.hasOwnProperty(key)) {
        decodeMap[codes[key]] = key;
    }
}

/**
 * Encodes plaintext into a sequence of A/B using Baconian cipher,
 * then embeds this sequence by casing letters in the message (cover text).
 * A is represented by lowercase, B by uppercase. Non-letter characters
 * in the plaintext are encoded as spaces.
 */
function baconEncode(plainText, message) {
    // 1. Convert plaintext to A/B sequence
    const pt = plainText.toLowerCase();
    let encodedAB = '';
    for (const char of pt) {
        if (char >= 'a' && char <= 'z') {
            encodedAB += codes[char];
        } else {
            encodedAB += codes[' ']; // Encode non-letters as space
        }
    }

    // 2. Embed A/B sequence into the message by changing letter case
    const mg = message.toLowerCase();
    let result = '';
    let count = 0; // Index for the encodedAB sequence
    for (const c of mg) {
        if (c >= 'a' && c <= 'z') {
            result += encodedAB[count] === 'A' ? c : c.toUpperCase(); // 'A' lower case, 'B' upper case
            count++;
            if (count === encodedAB.length) break; // all bits hidden
        } else {
            result += c;
        }
    }
    return result;
}

/**
 * Decodes a message encoded with Baconian cipher by extracting A/B
 * sequences from letter casing (lowercase=A, uppercase=B) and
 * converting them back to characters.
 */
function baconDecode(message) {
    // 1. Extract the A/B sequence from letter casing
    let extractedAB = '';
    for (const char of message) {
        if (char >= 'a' && char <= 'z') {
            extractedAB += 'A'; // Lowercase means 'A'
        } else if (char >= 'A' && char <= 'Z') {
            extractedAB += 'B'; // Uppercase means 'B'
        }
    }

    // 2. Convert A/B sequence back to characters, five at a time
    let decodedText = '';
    for (let i = 0; i < extractedAB.length; i += 5) {
        const decodedChar = decodeMap[extractedAB.substring(i, i + 5)];
        if (decodedChar !== undefined) {
            decodedText += decodedChar;
        }
    }
    return decodedText;
}

// Main execution logic
function main() {
    const plainText = "the quick brown fox jumps over the lazy dog";
    const message = "bacon's cipher is a method of steganography created by francis bacon. " +
        "this task is to implement a program for encryption and decryption of " +
        "plaintext using the simple alphabet of the baconian cipher or some " +
        "other kind of representation of this alphabet (make anything signify anything). " +
        "the baconian alphabet may optionally be extended to encode all lower " +
        "case characters individually and/or adding a few punctuation characters " +
        "such as the space.";

    const cipherText = baconEncode(plainText, message);
    console.log("Cipher text ->\n" + cipherText);

    const decodedText = baconDecode(cipherText);
    console.log("\nHidden text ->\n" + decodedText);
}

main();
