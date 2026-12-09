---
[dependencies]
---
use std::fs::File;
use std::io::{self, BufReader, Read};
use std::path::Path;

fn main() -> io::Result<()> {
    // 1. Using a relative path or current directory is more portable 
    // than current_exe() in many environments.
    let path = Path::new("/rsc/input.txt");

    // 2. Open file and read character by character
    match File::open(&path) {
        Ok(file) => {
            let mut reader = BufReader::new(file);
            let mut content = String::new();
            
            // Read entire content to a string to safely iterate over Unicode chars
            // This mirrors the UTF-8 safety of the Python script
            if let Ok(_) = reader.read_to_string(&mut content) {
                for c in content.chars() {
                    println!("{}", c);
                }
            }
        }
        Err(e) => {
            // Replicates the try-except IOError logic
            println!("An error occurred: {}", e);
        }
    }

    Ok(())
}
