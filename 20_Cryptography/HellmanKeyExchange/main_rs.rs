---
[dependencies]
---
// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Existing Rust version from this collection (written before the 18-language conversion).

fn main() {
    let p: u64 = 23;
    let g: u64 = 5;

    // Alice
    let a_private: u32 = 6;
    let a_public = modular_pow(g, a_private, p);

    // Bob
    let b_private: u32 = 15;
    let b_public = modular_pow(g, b_private, p);

    // Shared Secret
    let alice_secret = modular_pow(b_public, a_private, p);
    let bob_secret = modular_pow(a_public, b_private, p);

    println!("Alice's Secret: {}", alice_secret);
    println!("Bob's Secret: {}", bob_secret);
}

// Helper function for (base^exp) % mod
fn modular_pow(mut base: u64, mut exp: u32, modulus: u64) -> u64 {
    let mut res = 1;
    base %= modulus;
    while exp > 0 {
        if exp % 2 == 1 { res = (res * base) % modulus; }
        base = (base * base) % modulus;
        exp /= 2;
    }
    res
}