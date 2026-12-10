---
[dependencies]
---
// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::fs::File;
use std::io::{self, BufRead, BufReader};
use std::path::Path;

fn count_letters<P: AsRef<Path>>(file_path: P) -> io::Result<[u32; 26]> {
    let mut results = [0u32; 26];
    
    // Using BufReader is memory efficient for large files
    let file = File::open(file_path)?;
    let reader = BufReader::new(file);

    for line in reader.lines() {
        let line = line?;
        for c in line.chars() {
            if c.is_ascii_alphabetic() {
                // Convert to lowercase and get the 0-25 index
                let index = (c.to_ascii_lowercase() as u8 - b'a') as usize;
                results[index] += 1;
            }
        }
    }

    Ok(results)
}

fn main() -> io::Result<()> {
    // Note: In Rust, you'd typically place 'unixdict.txt' in the project root
    let source_data = "rsc/unixdict.txt";
    
    match count_letters(source_data) {
        Ok(counts) => {
            for (i, &count) in counts.iter().enumerate() {
                let letter = (i as u8 + b'a') as char;
                println!("{}={}", letter, count);
            }
        }
        Err(e) => eprintln!("Error reading file: {}", e),
    }

    Ok(())
}