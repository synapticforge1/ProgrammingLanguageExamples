---
[dependencies]
---
use std::fs;
use std::path::Path;

fn main() -> std::io::Result<()> {
    // 1. Get the directory of this source file at compile time
    let current_file = file!();
    let cwd = Path::new(current_file).parent().unwrap_or(Path::new("."));

    // 2. Join path and read to string (replaces with open(...) as file)
    let input_path = cwd.join("/rsc/input.txt");
    let content = fs::read_to_string(input_path)?;

    print!("{}", content);
    Ok(())
}
