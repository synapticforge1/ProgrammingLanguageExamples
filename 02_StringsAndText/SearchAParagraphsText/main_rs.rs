---
[dependencies]
---
use std::fs;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    // In Rust, 'current_dir' is the folder the terminal is in,
    // not necessarily where the script sits.
    let mut path = std::env::current_dir()?;
    path.push("rsc\\Traceback.txt");

    // Read the entire file into a String
    let raw_text = fs::read_to_string(path)?;

    // Split by double newline (handles both Unix \n\n and Windows \r\n\r\n)
    let paragraphs = raw_text.split("\n\n");

    for p in paragraphs {
        if p.contains("SystemError") {
            let header = "Traceback (most recent call last):";

            if let Some(index) = p.find(header) {
                println!("{}", &p[index..]);
                println!("----------------");
            }
        }
    }

    Ok(())
}
