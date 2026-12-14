// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the two console.log calls join the label and the text with + instead of a comma, which printed a stray space.
const codes: { [key: string]: string } = {
        'a': "AAAAA", 'b': "AAAAB", 'c': "AAABA", 'd': "AAABB", 'e': "AABAA",
        'f': "AABAB", 'g': "AABBA", 'h': "AABBB", 'i': "ABAAA", 'j': "ABAAB",
        'k': "ABABA", 'l': "ABABB", 'm': "ABBAA", 'n': "ABBAB", 'o': "ABBBA",
        'p': "ABBBB", 'q': "BAAAA", 'r': "BAAAB", 's': "BAABA", 't': "BAABB",
        'u': "BABAA", 'v': "BABAB", 'w': "BABBA", 'x': "BABBB", 'y': "BBAAA",
        'z': "BBAAB", ' ': "BBBAA", // use ' ' to denote any non-letter
      };
      
      function encode(plainText: string, message: string): string {
        const pt = plainText.toLowerCase();
        let sb = '';
        for (const c of pt) {
          if (c >= 'a' && c <= 'z') sb += codes[c];
          else sb += codes[' '];
        }
        const et = sb;
        const mg = message.toLowerCase();  // 'A's to be in lower case, 'B's in upper case
        sb = '';
        let count = 0;
        for (const c of mg) {
          if (c >= 'a' && c <= 'z') {
            if (et[count] === 'A') sb += c;
            else sb += c.toUpperCase(); // upper case equivalent
            count++;
            if (count === et.length) break;
          }
          else sb += c;
        }
        return sb;
      }
      
      function decode(message: string): string {
        let sb = '';
        for (const c of message) {
          if (c >= 'a' && c <= 'z') sb += 'A';
          else if (c >= 'A' && c <= 'Z') sb += 'B';
        }
        const et = sb;
        sb = '';
        for (let i = 0; i < et.length; i += 5) {
          const quintet = et.substring(i, i + 5);
          const key = Object.keys(codes).find(key => codes[key] === quintet);
          if (key) {
            sb += key;
          }
        }
        return sb;
      }
      
      // Example usage:
      const plainText = "the quick brown fox jumps over the lazy dog";
      const message = "bacon's cipher is a method of steganography created by francis bacon. " +
        "this task is to implement a program for encryption and decryption of " +
        "plaintext using the simple alphabet of the baconian cipher or some " +
        "other kind of representation of this alphabet (make anything signify anything). " +
        "the baconian alphabet may optionally be extended to encode all lower " +
        "case characters individually and/or adding a few punctuation characters " +
        "such as the space.";
      const cipherText = encode(plainText, message);
      console.log("Cipher text ->\n" + cipherText);
      const decodedText = decode(cipherText);
      console.log("\nHidden text ->\n" + decodedText);
      
      
      