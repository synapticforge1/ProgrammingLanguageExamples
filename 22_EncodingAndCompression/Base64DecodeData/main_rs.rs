---
[dependencies]
base64 = "0.22.1"
---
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
