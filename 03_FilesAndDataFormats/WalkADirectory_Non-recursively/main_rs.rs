---
[dependencies]
regex = "1"
---
// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for current Rust: docopt and rustc_serialize are gone, so the pattern is fixed. See ATTRIBUTION.md.
// Walks the committed fixture folder rsc (not the current folder), matches the file name, and sorts the names (directory order is not fixed).
use regex::Regex;

fn main() {
    let re = Regex::new(r"\.mp3$").unwrap();
    let paths = std::fs::read_dir("rsc").unwrap();

    let mut names: Vec<String> = Vec::new();
    for path in paths {
        let path = path.unwrap().path();
        let name = path.file_name().unwrap().to_str().unwrap().to_string();

        if re.is_match(&name) {
            names.push(name);
        }
    }
    names.sort();
    for name in names {
        println!("{}", name);
    }
}
