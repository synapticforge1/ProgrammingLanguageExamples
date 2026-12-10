---
[dependencies]
sha2 = "0.10"
---
// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use sha2::{Digest, Sha256};

fn main() {
    let text = "Rosetta code";

    // Create a Sha256 object
    let mut hasher = Sha256::new();

    // Write input message
    hasher.update(text.as_bytes());

    // Read hash digest
    let result = hasher.finalize();

    // Format as hex string
    println!("{:x}", result);
    // Output: 764faf5c61ac315f1497f9dfa542713965b785e5cc2f707d6468d7d1124cdfcf
}
