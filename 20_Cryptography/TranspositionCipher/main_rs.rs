---
[dependencies]
---
// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Existing Rust version from this collection (written before the 18-language conversion).
fn encrypt_transposition(key: usize, message: &str) -> String {
    // Remove spaces
    let clean_message: String = message.chars().filter(|c| !c.is_whitespace()).collect();
    let columns = key;
    let rows = (clean_message.len() as f64 / columns as f64).ceil() as usize;
    
    // Pad with 'X' to fill the grid
    let total_cells = rows * columns;
    let mut padded_message = clean_message;
    while padded_message.len() < total_cells {
        padded_message.push('X');
    }
    
    let chars: Vec<char> = padded_message.chars().collect();
    let mut ciphertext = String::new();
    
    // Read column by column
    for col in 0..columns {
        for row in 0..rows {
            let index = col + (row * columns);
            ciphertext.push(chars[index]);
        }
    }
    
    ciphertext
}

fn decrypt_transposition(key: usize, ciphertext: &str) -> String {
    let columns = key;
    let rows = (ciphertext.len() as f64 / columns as f64).ceil() as usize;
    
    // Prepare a vector to hold the grid characters
    let mut plaintext_grid = vec![' '; ciphertext.len()];
    let cipher_chars: Vec<char> = ciphertext.chars().collect();
    
    // Fill the grid column by column
    let mut char_idx = 0;
    for col in 0..columns {
        for row in 0..rows {
            let index = col + (row * columns);
            if char_idx < cipher_chars.len() {
                plaintext_grid[index] = cipher_chars[char_idx];
                char_idx += 1;
            }
        }
    }
    
    plaintext_grid.into_iter().collect()
}

fn main() {
    let key = 4;
    let original = "MEETMEATTHEPARK";
    
    let encrypted = encrypt_transposition(key, original);
    let decrypted = decrypt_transposition(key, &encrypted);
    
    // Including key and original in the output as requested
    println!("Key:       {}", key);
    println!("Original:  {}", original);
    println!("Encrypted: {}", encrypted);
    println!("Decrypted: {}", decrypted);
}
