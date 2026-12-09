// This script must be un in the terminal
// due to the interactivity of input/output
---
[dependencies]
---
use std::io::{self, Write};

#[derive(PartialEq)]
enum PlayfairOption {
    NoQ,
    IEqualsJ,
}

struct Playfair {
    table: [[char; 5]; 5],
    pfo: PlayfairOption,
}

impl Playfair {
    fn new(keyword: &str, pfo: PlayfairOption) -> Self {
        let mut table = [[' '; 5]; 5];
        let mut used = [false; 26];

        // Mark excluded letter based on option
        match pfo {
            PlayfairOption::NoQ => used[16] = true,     // Q is index 16
            PlayfairOption::IEqualsJ => used[9] = true, // J is index 9
        }

        let alphabet = format!("{}{}", keyword.to_uppercase(), "ABCDEFGHIJKLMNOPQRSTUVWXYZ");
        let mut row = 0;
        let mut col = 0;

        for c in alphabet.chars() {
            if !c.is_ascii_alphabetic() {
                continue;
            }
            let idx = (c as u8 - b'A') as usize;

            if !used[idx] {
                table[row][col] = c;
                used[idx] = true;
                col += 1;
                if col == 5 {
                    col = 0;
                    row += 1;
                }
                if row == 5 {
                    break;
                }
            }
        }

        Playfair { table, pfo }
    }

    fn get_clean_text(&self, plain_text: &str) -> String {
        let mut clean = String::new();
        let mut prev_char: Option<char> = None;

        for c in plain_text.to_uppercase().chars() {
            if !c.is_ascii_alphabetic() {
                continue;
            }

            let mut next_char = c;
            if next_char == 'Q' && self.pfo == PlayfairOption::NoQ {
                continue;
            }
            if next_char == 'J' && self.pfo == PlayfairOption::IEqualsJ {
                next_char = 'I';
            }

            if Some(next_char) == prev_char {
                clean.push('X');
            }
            clean.push(next_char);
            prev_char = Some(next_char);
        }

        if clean.len() % 2 != 0 {
            let last = clean.chars().last().unwrap_or(' ');
            clean.push(if last != 'X' { 'X' } else { 'Z' });
        }
        clean
    }

    fn find_char(&self, c: char) -> (usize, usize) {
        for r in 0..5 {
            for col in 0..5 {
                if self.table[r][col] == c {
                    return (r, col);
                }
            }
        }
        (0, 0)
    }

    fn encode(&self, plain_text: &str) -> String {
        let clean = self.get_clean_text(plain_text);
        let chars: Vec<char> = clean.chars().collect();
        let mut cipher = String::new();

        for i in (0..chars.len()).step_by(2) {
            let (r1, c1) = self.find_char(chars[i]);
            let (r2, c2) = self.find_char(chars[i + 1]);

            if r1 == r2 {
                cipher.push(self.table[r1][(c1 + 1) % 5]);
                cipher.push(self.table[r2][(c2 + 1) % 5]);
            } else if c1 == c2 {
                cipher.push(self.table[(r1 + 1) % 5][c1]);
                cipher.push(self.table[(r2 + 1) % 5][c2]);
            } else {
                cipher.push(self.table[r1][c2]);
                cipher.push(self.table[r2][c1]);
            }
            if i < chars.len() - 2 {
                cipher.push(' ');
            }
        }
        cipher
    }

    fn decode(&self, cipher_text: &str) -> String {
        let parts: Vec<&str> = cipher_text.split_whitespace().collect();
        let mut decoded = String::new();

        for (idx, part) in parts.iter().enumerate() {
            let chars: Vec<char> = part.chars().collect();
            let (r1, c1) = self.find_char(chars[0]);
            let (r2, c2) = self.find_char(chars[1]);

            if r1 == r2 {
                decoded.push(self.table[r1][(c1 + 4) % 5]);
                decoded.push(self.table[r2][(c2 + 4) % 5]);
            } else if c1 == c2 {
                decoded.push(self.table[(r1 + 4) % 5][c1]);
                decoded.push(self.table[(r2 + 4) % 5][c2]);
            } else {
                decoded.push(self.table[r1][c2]);
                decoded.push(self.table[r2][c1]);
            }
            if idx < parts.len() - 1 {
                decoded.push(' ');
            }
        }
        decoded
    }

    fn print_table(&self) {
        println!("The table to be used is :\n");
        for row in &self.table {
            println!(
                "{}",
                row.iter()
                    .collect::<Vec<_>>()
                    .into_iter()
                    .map(|c| c.to_string())
                    .collect::<Vec<_>>()
                    .join(" ")
            );
        }
    }
}

fn input(prompt: &str) -> String {
    print!("{}", prompt);
    io::stdout().flush().unwrap();
    let mut input = String::new();
    io::stdin()
        .read_line(&mut input)
        .expect("Failed to read line");
    input.trim().to_string()
}

fn main() {
    let keyword = input("Enter Playfair keyword : ");

    let mut ignore_q = String::new();
    while ignore_q != "y" && ignore_q != "n" {
        ignore_q = input("Ignore Q when building table y/n : ").to_lowercase();
    }

    let pfo = if ignore_q == "y" {
        PlayfairOption::NoQ
    } else {
        PlayfairOption::IEqualsJ
    };
    let playfair = Playfair::new(&keyword, pfo);
    playfair.print_table();

    let plain_text = input("\nEnter plain text : ");
    let encoded = playfair.encode(&plain_text);
    println!("\nEncoded text is : {}", encoded);

    let decoded = playfair.decode(&encoded);
    println!("Decoded text is : {}", decoded);
}
