---
[dependencies]
md-5 = "0.10"
---
// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use md5::{Digest, Md5};

fn generate_md5(text: &str) -> String {
    let mut hasher = Md5::new();

    // 1. Write input data
    hasher.update(text.as_bytes());

    // 2. Read hash digest
    let result = hasher.finalize();

    // 3. Format as lowercase hex
    format!("{:x}", result)
}

fn main() {
    let input = "Hello, World!";
    let hashed_output = generate_md5(input);

    println!("Original Text: {}", input);
    println!("MD5 Hash:      {}", hashed_output);
}
