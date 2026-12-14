---
[dependencies]
---
// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the square's pprint rows no longer print a stray trailing comma, matching main_py.py and the RC output.

use std::collections::HashMap;

type Square = Vec<Vec<char>>;

fn create_polybius_square(alphabet: &str) -> Square {
    let size = (alphabet.len() as f64).sqrt().ceil() as usize;
    alphabet
        .chars()
        .collect::<Vec<char>>()
        .chunks(size)
        .map(|chunk| chunk.to_vec())
        .collect()
}

fn create_polybius_map(square: &Square) -> HashMap<char, (usize, usize)> {
    let mut map = HashMap::new();
    for (i, row) in square.iter().enumerate() {
        for (j, &col) in row.iter().enumerate() {
            map.insert(col, (i + 1, j + 1));
        }
    }
    map
}

fn encrypt(message: &str, square: &Square) -> String {
    let map = create_polybius_map(square);
    let coords: Vec<(usize, usize)> = message
        .chars()
        .filter_map(|c| map.get(&c).copied())
        .collect();

    let mut flattened = Vec::with_capacity(coords.len() * 2);
    for (r, _) in &coords { flattened.push(*r); }
    for (_, c) in &coords { flattened.push(*c); }

    flattened
        .chunks(2)
        .map(|pair| square[pair[0] - 1][pair[1] - 1])
        .collect()
}

fn decrypt(message: &str, square: &Square) -> String {
    let map = create_polybius_map(square);
    let flattened: Vec<usize> = message
        .chars()
        .filter_map(|c| map.get(&c))
        .flat_map(|&(r, c)| vec![r, c])
        .collect();

    let mid = flattened.len() / 2;
    let rows = &flattened[0..mid];
    let cols = &flattened[mid..];

    rows.iter()
        .zip(cols.iter())
        .map(|(&r, &c)| square[r - 1][c - 1])
        .collect()
}

fn normalize(message: &str) -> String {
    message.to_uppercase().replace('J', "I")
}

/// Custom formatter to replicate Python's pprint(tuple(tuple(str)))
fn python_pprint(square: &Square) {
    print!("(");
    for (i, row) in square.iter().enumerate() {
        let row_str = row.iter()
            .map(|c| format!("'{}'", c))
            .collect::<Vec<_>>()
            .join(", ");
        
        // Match Python's trailing comma for single-element tuples and indentation
        if i == 0 {
            println!("({}),", row_str);
        } else if i == square.len() - 1 {
            print!(" ({}))", row_str);
        } else {
            println!(" ({}),", row_str);
        }
    }
    println!();
}

fn main() {
    let typical_square = create_polybius_square("ABCDEFGHIKLMNOPQRSTUVWXYZ");
    let example_square = create_polybius_square("BGWKZQPNDSIOAXEFCLUMTHYVR");
    let playfire_square = create_polybius_square("PLAYFIREXMBCDGHKNOQSTUVWZ");
    let alnum_square = create_polybius_square("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

    let test_cases = vec![
        ("ATTACKATDAWN".to_string(), &typical_square),
        ("FLEEATONCE".to_string(), &example_square),
        ("FLEEATONCE".to_string(), &typical_square),
        (normalize("The invasion will start on the first of January"), &playfire_square),
        ("The invasion will start on the first of January".to_uppercase(), &alnum_square),
    ];

    for (message, square) in test_cases {
        python_pprint(square);
        let encrypted = encrypt(&message, square);
        println!("Message  : {}", message);
        println!("Encrypted: {}", encrypted);
        println!("Decrypted: {}", decrypt(&encrypted, square));
        println!();
    }
}