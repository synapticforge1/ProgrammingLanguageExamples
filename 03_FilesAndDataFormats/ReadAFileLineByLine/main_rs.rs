---
[dependencies]
---
// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: path.push("rsc/input.txt") (was "/rsc/input.txt", an absolute path that replaced the folder), so the file is found.
use std::fs::File;
use std::io::{self, BufRead, BufReader};

fn main() -> io::Result<()> {
    // 1. Get the current working directory where you are running the command
    let mut path = std::env::current_dir()?;
    path.push("rsc/input.txt");

    // 2. Open the file
    // If this still fails, ensure input.txt is in the same folder you are running cargo from.
    let file = File::open(&path).map_err(|e| {
        eprintln!("Error: Could not find file at {:?}", path);
        e
    })?;
    
    let reader = BufReader::new(file);

    // 3. Iterate over lines and strip whitespace
    for line in reader.lines() {
        let line = line?;
        println!("{}", line.trim());
    }

    Ok(())
}
