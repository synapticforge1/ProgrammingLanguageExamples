---
[dependencies]
rand = "0.8"
---
use rand::seq::SliceRandom;
use rand::thread_rng;

const PRINTABLE: &str = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

fn encode(plaintext: &str, key: &str) -> String {
    let key_chars: Vec<char> = key.chars().collect();
    plaintext
        .chars()
        .map(|c| {
            let idx = PRINTABLE.find(c).expect("Character not in printable set");
            key_chars[idx]
        })
        .collect()
}

fn decode(ciphertext: &str, key: &str) -> String {
    let printable_chars: Vec<char> = PRINTABLE.chars().collect();
    ciphertext
        .chars()
        .map(|c| {
            let idx = key.find(c).expect("Character not in key");
            printable_chars[idx]
        })
        .collect()
}

fn main() {
    let mut chars: Vec<char> = PRINTABLE.chars().collect();
    let mut rng = thread_rng();
    chars.shuffle(&mut rng);
    let example_key: String = chars.into_iter().collect();

    let original = "A simple example.";
    let encoded = encode(original, &example_key);
    let decoded = decode(&encoded, &example_key);

    println!("The original is: {}", original);
    println!("Encoding it with the key: {}", example_key);
    println!("Gives: {}", encoded);
    println!("Decoding it by the same key gives: {}", decoded);
}
