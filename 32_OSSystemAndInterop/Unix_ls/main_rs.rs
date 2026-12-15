// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to sort the names and use current Rust. See ATTRIBUTION.md.
use std::fs;
use std::io;

fn main() -> io::Result<()> {
    let mut names: Vec<String> = Vec::new();
    for x in fs::read_dir(".")? {
        names.push(x?.file_name().to_string_lossy().into_owned());
    }
    names.sort();
    for n in names {
        println!("{}", n);
    }
    Ok(())
}
