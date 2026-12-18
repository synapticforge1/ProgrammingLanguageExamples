---
[dependencies]
---
// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: reads rsc/input.txt relative to the working directory (the example folder); the old code joined
// "/rsc/input.txt" (an absolute path) onto the source file's directory and could not find the file.
use std::env;
use std::fs;

fn main() -> std::io::Result<()> {
    let cwd = env::current_dir()?;

    let input_path = cwd.join("rsc/input.txt");
    let content = fs::read_to_string(input_path)?;

    println!("{}", content);
    Ok(())
}
