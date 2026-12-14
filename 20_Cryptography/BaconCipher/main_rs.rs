---
[dependencies]
---
// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;

struct BaconCipher {
    codes: HashMap<char, &'static str>,
    reverse_codes: HashMap<String, char>,
}

impl BaconCipher {
    fn new() -> Self {
        let mut codes = HashMap::new();
        codes.insert('a', "AAAAA"); codes.insert('b', "AAAAB"); codes.insert('c', "AAABA");
        codes.insert('d', "AAABB"); codes.insert('e', "AABAA"); codes.insert('f', "AABAB");
        codes.insert('g', "AABBA"); codes.insert('h', "AABBB"); codes.insert('i', "ABAAA");
        codes.insert('j', "ABAAB"); codes.insert('k', "ABABA"); codes.insert('l', "ABABB");
        codes.insert('m', "ABBAA"); codes.insert('n', "ABBAB"); codes.insert('o', "ABBBA");
        codes.insert('p', "ABBBB"); codes.insert('q', "BAAAA"); codes.insert('r', "BAAAB");
        codes.insert('s', "BAABA"); codes.insert('t', "BAABB"); codes.insert('u', "BABAA");
        codes.insert('v', "BABAB"); codes.insert('w', "BABBA"); codes.insert('x', "BABBB");
        codes.insert('y', "BBAAA"); codes.insert('z', "BBAAB"); codes.insert(' ', "BBBAA");

        let mut reverse_codes = HashMap::new();
        for (&key, &val) in codes.iter() {
            reverse_codes.insert(val.to_string(), key);
        }

        BaconCipher { codes, reverse_codes }
    }

    fn encode(&self, plain_text: &str, message: &str) -> String {
        // Step 1: Convert plaintext to the A/B sequence
        let mut encoded_binary = String::new();
        for c in plain_text.to_lowercase().chars() {
            if c.is_ascii_lowercase() {
                encoded_binary.push_str(self.codes.get(&c).unwrap_or(&"BBBAA"));
            } else {
                encoded_binary.push_str(self.codes.get(&' ').unwrap());
            }
        }

        // Step 2: Hide the A/B sequence in the message casing
        let mut result = String::new();
        let mut binary_chars = encoded_binary.chars();

        for c in message.chars() {
            if c.is_ascii_alphabetic() {
                if let Some(bit) = binary_chars.next() {
                    if bit == 'A' {
                        result.push(c.to_ascii_lowercase());
                    } else {
                        result.push(c.to_ascii_uppercase());
                    }
                } else {
                    // Stop if we run out of bits to hide
                    break;
                }
            } else {
                result.push(c);
            }
        }
        result
    }

    fn decode(&self, cipher_text: &str) -> String {
        // Step 1: Extract the A/B sequence based on casing
        let mut binary_string = String::new();
        for c in cipher_text.chars() {
            if c.is_ascii_lowercase() {
                binary_string.push('A');
            } else if c.is_ascii_uppercase() {
                binary_string.push('B');
            }
        }

        // Step 2: Convert quintets back to characters
        let mut result = String::new();
        for chunk in binary_string.as_bytes().chunks(5) {
            if chunk.len() == 5 {
                let quintet = std::str::from_utf8(chunk).unwrap();
                if let Some(&letter) = self.reverse_codes.get(quintet) {
                    result.push(letter);
                }
            }
        }
        result
    }
}

fn main() {
    let bacon = BaconCipher::new();

    let plain_text = "the quick brown fox jumps over the lazy dog";
    let message = "bacon's cipher is a method of steganography created by francis bacon. \
                   this task is to implement a program for encryption and decryption of \
                   plaintext using the simple alphabet of the baconian cipher or some \
                   other kind of representation of this alphabet (make anything signify anything). \
                   the baconian alphabet may optionally be extended to encode all lower \
                   case characters individually and/or adding a few punctuation characters \
                   such as the space.";

    let cipher_text = bacon.encode(plain_text, message);
    println!("Cipher text ->\n{}", cipher_text);

    let decoded_text = bacon.decode(&cipher_text);
    println!("\nHidden text ->\n{}", decoded_text);
}