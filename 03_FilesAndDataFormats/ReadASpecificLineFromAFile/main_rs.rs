---
[dependencies]
---
// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the path is built from "rsc/input.txt"; push("/rsc/input.txt") replaced the whole path with a root path, so the file was not found.
use std::env;
use std::fs::File;
use std::io::{BufRead, BufReader};

fn main() {
    if let Err(e) = run() {
        eprintln!("{}", e);
    }
}

fn run() -> Result<(), String> {
    // current_dir() is usually more reliable for local script execution
    let mut file_path = env::current_dir()
        .map_err(|_| "Failed to get current working directory".to_string())?;
    
    file_path.push("rsc/input.txt");

    let file = File::open(&file_path)
        .map_err(|_| "File 'input.txt' not found in current directory.".to_string())?;
    
    let reader = BufReader::new(file);
    let mut lines = reader.lines();

    // Skip 6 lines and get the 7th
    match lines.nth(6) {
        Some(Ok(line)) => {
            let trimmed = line.trim();
            if trimmed.is_empty() {
                println!("The seventh line is empty");
            } else {
                println!("The seventh line is : {}", trimmed);
            }
        }
        Some(Err(_)) => return Err("An error occurred while reading the file.".to_string()),
        None => println!("There are fewer than 7 lines in the file"),
    }

    Ok(())
}