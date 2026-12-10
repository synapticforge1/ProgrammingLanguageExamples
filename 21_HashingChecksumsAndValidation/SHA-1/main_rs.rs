---
[dependencies]
sha1 = "0.10"
---
// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Based on the Rosetta Code Rust solution (GFDL 1.3) saved earlier in this collection (SHA-1_rs.rs), adapted to the shared test data and the sha1 0.10 API. See ATTRIBUTION.md.
use sha1::{Digest, Sha1};

fn main() {
    let mut hash_msg = Sha1::new();
    hash_msg.update(b"Ars longa, vita brevis");
    println!("{:x}", hash_msg.finalize());
}
