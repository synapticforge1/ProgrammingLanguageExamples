---
[dependencies]
---
// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::io::{self, Write};

fn main() {
    // Mimics askinteger
    print!("Enter a Number: ");
    io::stdout().flush().unwrap();
    let mut number_str = String::new();
    io::stdin().read_line(&mut number_str).unwrap();
    let number: i32 = number_str.trim().parse().unwrap_or(0);

    // Mimics askstring
    print!("Enter a String: ");
    io::stdout().flush().unwrap();
    let mut string = String::new();
    io::stdin().read_line(&mut string).unwrap();
    let string = string.trim();

    // Mimics showinfo
    println!("\n--- Results ---");
    println!("Your input:\n {} {}", number, string);
}
