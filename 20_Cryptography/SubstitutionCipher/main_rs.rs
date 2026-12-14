// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D18): the random key (rand crate) is now a fixed shuffle made with the minstd generator (start 1, state = state * 48271 mod 2147483647).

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

fn minstd_shuffle(chars: &mut Vec<char>) {
    let mut state: u64 = 1;
    for i in (1..chars.len()).rev() {
        state = state * 48271 % 2147483647;
        let j = (state % (i as u64 + 1)) as usize;
        chars.swap(i, j);
    }
}

fn main() {
    let mut chars: Vec<char> = PRINTABLE.chars().collect();
    minstd_shuffle(&mut chars);
    let example_key: String = chars.into_iter().collect();

    let original = "A simple example.";
    let encoded = encode(original, &example_key);
    let decoded = decode(&encoded, &example_key);

    println!("The original is: {}", original);
    println!("Encoding it with the key: {}", example_key);
    println!("Gives: {}", encoded);
    println!("Decoding it by the same key gives: {}", decoded);
}
