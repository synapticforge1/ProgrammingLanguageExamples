---
[dependencies]
unicode_names2 = "0.6.0"
---
// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use unicode_names2;

fn utf8_encode(code_point: u32) -> Vec<u8> {
    let c = std::char::from_u32(code_point).unwrap_or(' ');
    let mut buf = [0; 4];
    c.encode_utf8(&mut buf).as_bytes().to_vec()
}

fn utf8_decode(bytes: &[u8]) -> u32 {
    let s = std::str::from_utf8(bytes).expect("Invalid UTF-8");
    s.chars().next().unwrap() as u32
}

fn main() {
    let code_points = [0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E];

    println!("Char  Name                                 Unicode  UTF-8         Decoded");

    for &cp in &code_points {
        let character = std::char::from_u32(cp).unwrap_or(' ');
        
        // Match Python's unicodedata.name()
        let name = unicode_names2::name(character)
            .map(|n| n.to_string())
            .unwrap_or_else(|| "".to_string());

        let unicode_hex = format!("U+{:05X}", cp);
        let bytes = utf8_encode(cp);
        let utf8_hex = bytes.iter()
            .map(|b| format!("{:02X}", b))
            .collect::<Vec<_>>()
            .join(" ");

        let decoded_cp = utf8_decode(&bytes);
        let decoded_char = std::char::from_u32(decoded_cp).unwrap_or(' ');

        // Dynamic padding to match your Python logic
        let n = if cp <= 0xFFFF { 4 } else { 5 };
        let m = if decoded_cp <= 0xFFFF { 12 } else { 11 };

        println!("{:<n$}  {:<35}  {}  {:<m$}  {}", 
            character, name, unicode_hex, utf8_hex, decoded_char,
            n=n, m=m
        );
    }
}