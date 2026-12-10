---
[dependencies]
sha2 = "0.10"
---
// Original example from this collection (not a Rosetta Code task): miniMiner
// Existing Rust version from this collection (written before the 18-language conversion).
use sha2::{Sha256, Digest};
// 1 zero -> average guesses req'd = 16
// 2 zero -> average guesses req'd = 295
// 3 zero -> average guesses req'd = 8,362
// 4 zero -> average guesses req'd = 23,109
// 5 zero -> average guesses req'd = 1,860,935
// 6 zero -> average guesses req'd = 6,085,416
// 7 zero -> average guesses req'd = 442,079,530
// 8 zero -> average guesses req'd = 4,294,967,296

fn mine(text: &str, difficulty: &str, start_nonce: u64, step_by: u64, limit: u64) -> Option<u64> {
    let mut nonce = start_nonce;
    while nonce < limit {
        let input = format!("{}{}", text, nonce);
        
        // Double SHA-256
        let mut h1 = Sha256::new();
        h1.update(input.as_bytes());
        let res1 = h1.finalize();
        
        let mut h2 = Sha256::new();
        h2.update(res1);
        let hash_hex = format!("{:x}", h2.finalize());

        if hash_hex.starts_with(difficulty) {
            return Some(nonce);
        }

        nonce += step_by;
    }
    None
}

fn main() {
    let text = "Rosetta code";
    let difficulty = "000000";
    let range_limit = 13000000;

    // PASS 1: EVEN
    println!("Starting PASS 1: Even numbers only...");
    if let Some(n) = mine(text, difficulty, 0, 2, range_limit) {
        println!("Success! Found in Even Pass. Nonce: {}", n);
        return;
    }

    // PASS 2: ODD
    println!("Even Pass failed. Starting PASS 2: Odd numbers only...");
    if let Some(n) = mine(text, difficulty, 1, 2, range_limit) {
        println!("Success! Found in Odd Pass. Nonce: {}", n);
        return;
    }

    println!("No hash found within the range 0-{}", range_limit);
}
