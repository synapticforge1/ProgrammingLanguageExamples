// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn caesar(plain: &str, shift: u8) -> String {
    plain.chars()
        .map(|c| {
            let case = if c.is_uppercase() {'A'} else {'a'} as u8;
            if c.is_alphabetic() { (((c as u8 - case + shift) % 26) + case) as char } else { c }
        }).collect::<String>()
}

fn main() {
    // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    println!("{}", caesar("HI", 2));
    println!("{}", caesar("HI", 20));

    let plain = "The quick brown fox jumped over the lazy dogs";
    let cipher = caesar(plain, 11);
    println!("{}", plain);
    println!("{}", cipher);
    println!("{}", caesar(&cipher, 26 - 11));
}
