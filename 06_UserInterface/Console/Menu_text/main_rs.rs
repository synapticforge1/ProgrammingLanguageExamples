---
[dependencies]
---
// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::io::{self, Write};

fn menu(lst: &[&str]) -> String {
    let n = lst.len();
    loop {
        println!("\n   M E N U\n");
        for (i, item) in lst.iter().enumerate() {
            println!("{}: {}", i + 1, item);
        }

        print!("\nEnter your choice 1 - {} : ", n);
        io::stdout().flush().unwrap(); // Ensure the prompt prints before input

        let mut input = String::new();
        io::stdin()
            .read_line(&mut input)
            .expect("Failed to read line");

        if let Ok(index) = input.trim().parse::<usize>() {
            if index >= 1 && index <= n {
                return lst[index - 1].to_string();
            }
        }
    }
}

fn main() {
    let lst = [
        "fee fie",
        "huff and puff",
        "mirror mirror",
        "tick tock",
        "Exit",
    ];

    loop {
        let choice = menu(&lst);

        if choice == "Exit" {
            println!("\nGoodbye!");
            break;
        }

        println!("\nYou chose : {}", choice);
    }
}
