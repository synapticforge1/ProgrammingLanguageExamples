---
[dependencies]
---
// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/// Vigenere encryption and decryption

pub fn encrypt(message: &str, key: &str) -> String {
    let upper_key: Vec<u8> = key.to_uppercase().bytes().collect();
    let mut key_cycle = upper_key.iter().cycle();

    message
        .to_uppercase()
        .chars()
        .filter(|c| c.is_alphabetic())
        .map(|c| {
            let k = *key_cycle.next().unwrap();
            let shift = ((c as u8 + k - 2 * b'A') % 26) + b'A';
            shift as char
        })
        .collect()
}

pub fn decrypt(message: &str, key: &str) -> String {
    let upper_key: Vec<u8> = key.to_uppercase().bytes().collect();
    let mut key_cycle = upper_key.iter().cycle();

    message
        .chars()
        .map(|c| {
            let k = *key_cycle.next().unwrap();
            // Using (c - k + 26) to avoid underflow before the modulo
            let shift = ((c as u8 + 26 - k) % 26) + b'A';
            shift as char
        })
        .collect()
}

fn main() {
    let text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";
    let key = "VIGENERECIPHER";

    let encr = encrypt(text, key);
    let decr = decrypt(&encr, key);

    println!("{}", text);
    println!("Encrypted: {}", encr);
    println!("Decrypted: {}", decr);
}
