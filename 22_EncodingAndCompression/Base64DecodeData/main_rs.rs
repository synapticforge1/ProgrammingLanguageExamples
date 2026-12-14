---
[dependencies]
base64 = "0.22.1"
---
// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.rs
use base64::{engine::general_purpose, Engine as _};

fn main() {
    let data = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";

    // Decode the base64 string into a Vec<u8> (equivalent to a Buffer)
    let bytes = general_purpose::STANDARD
        .decode(data)
        .expect("Failed to decode base64");

    // Convert bytes to a UTF-8 string and print
    let decoded_string = String::from_utf8(bytes).expect("Found invalid UTF-8 data");

    println!("{}", decoded_string);
}
