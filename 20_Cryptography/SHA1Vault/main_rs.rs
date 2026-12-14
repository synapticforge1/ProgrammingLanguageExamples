---
[dependencies]
sha1 = "0.10"
hex = "0.4"
---
// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Existing Rust version from this collection (written before the 18-language conversion).
use sha1::{Sha1, Digest};
use std::env;

fn sha1_xor(data: &[u8], key: &str) -> Vec<u8> {
    let mut hasher = Sha1::new();
    hasher.update(key.as_bytes());
    let mask = hasher.finalize();

    data.iter()
        .enumerate()
        .map(|(i, byte)| byte ^ mask[i % mask.len()])
        .collect()
}

fn run_vault(text: &str, key: &str) {
    let text = text.trim();
    
    // Encrypt
    let encrypted = sha1_xor(text.as_bytes(), key);
    
    // Manual hex conversion (No 'hex' crate needed)
    let hex_out: String = encrypted.iter()
        .map(|b| format!("{:02x}", b))
        .collect();
    
    // Decrypted
    let decrypted_bytes = sha1_xor(&encrypted, key);
    let decrypted_text = String::from_utf8(decrypted_bytes).unwrap();

    println!("Message:   {}", text);
    println!("Encrypted: {}", hex_out);
    println!("Decrypted: {}", decrypted_text);
}

fn main() {
    let args: Vec<String> = env::args().skip(1).collect();
    let filtered: Vec<String> = args.into_iter()
        .filter(|a| a != "run" && !a.ends_with(".rs"))
        .collect();

    if !filtered.is_empty() {
        run_vault(&filtered.join(" "), "standard-key");
    } else {
        run_vault("Default Secret Message", "standard-key");
    }
}