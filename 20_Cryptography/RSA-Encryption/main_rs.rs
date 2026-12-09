---
[dependencies]
rsa = "0.9"
rand = "0.8"
sha2 = "0.10"
---
use rsa::{RsaPrivateKey, RsaPublicKey, Oaep};
use sha2::Sha256;
use rand::thread_rng;
use std::env;

fn main() {
    let args: Vec<String> = env::args().skip(1).collect();
    let message = if args.is_empty() {
        "Hello, this is a secret RSA message!".to_string()
    } else {
        args.join(" ")
    };

    println!("--- RSA Encryption/Decryption Demo (Rust) ---");

    // 1. Generate Keys
    println!("[1] Generating 2048-bit RSA keys...");
    let mut rng = thread_rng();
    let priv_key = RsaPrivateKey::new(&mut rng, 2048).expect("failed to generate key");
    let pub_key = RsaPublicKey::from(&priv_key);

    // 2. Original Message
    println!("[2] Original Message: {}", message);

    // 3. Encrypt
    let padding = Oaep::new::<Sha256>();
    let enc_data = pub_key
        .encrypt(&mut rng, padding, message.as_bytes())
        .expect("failed to encrypt");
    
    let hex_display: String = enc_data.iter().take(30).map(|b| format!("{:02x}", b)).collect();
    println!("[3] Encrypted (Hex): {}...", hex_display);

    // 4. Decrypt
    let padding_dec = Oaep::new::<Sha256>();
    let dec_data = priv_key
        .decrypt(padding_dec, &enc_data)
        .expect("failed to decrypt");
    
    let dec_msg = String::from_utf8(dec_data).expect("Invalid UTF-8");
    println!("[4] Decrypted Message: {}", dec_msg);
    println!("---------------------------------------------");
}