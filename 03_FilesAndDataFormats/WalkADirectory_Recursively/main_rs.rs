// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for the current toolchain (fs::walk_dir was removed from std, so a recursive fs::read_dir walks the tree), the fixture tree rsc/music, and sorted relative output. See ATTRIBUTION.md.
use std::fs;
use std::path::Path;

fn walk(root: &Path, dir: &Path, found: &mut Vec<String>) {
    for f in fs::read_dir(dir).unwrap() {
        let p = f.unwrap().path();
        if p.is_dir() {
            walk(root, &p, found);
        } else if p.extension().unwrap_or("".as_ref()) == "mp3" {
            let rel = p.strip_prefix(root).unwrap();
            found.push(rel.to_string_lossy().replace('\\', "/"));
        }
    }
}

fn main() {
    let root = Path::new("rsc/music");
    let mut found = Vec::new();
    walk(root, root, &mut found);
    found.sort();
    for f in found {
        println!("{}", f);
    }
}
