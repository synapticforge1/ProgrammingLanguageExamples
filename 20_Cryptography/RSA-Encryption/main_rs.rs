---
[dependencies]
num-bigint = "0.4.6"
num-traits = "0.2.19"
---
// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D35): rewritten to the Rosetta Code task (fixed key, no crypto library); the library version is in git history.
// Modular exponentiation follows the Rosetta Code Rust solution (num-bigint).
use num_bigint::BigUint;
use num_traits::{One, Zero};

fn mod_exp(b: &BigUint, e: &BigUint, n: &BigUint) -> Result<BigUint, &'static str> {
    if n.is_zero() {
        return Err("modulus is zero");
    }
    if b >= n {
        // base is too large and should be split into blocks
        return Err("base is >= modulus");
    }
    let mut bb = b.clone();
    let mut ee = e.clone();
    let mut result = BigUint::one();
    while !ee.is_zero() {
        if (&ee & BigUint::one()).is_one() {
            result = (result * &bb) % n;
        }
        ee >>= 1;
        bb = (&bb * &bb) % n;
    }
    Ok(result)
}

fn show(label: &str, value: &str) {
    println!("{:<24} {}", label, value);
}

fn main() {
    let n: BigUint = "9516311845790656153499716760847001433441357".parse().unwrap(); // p*q = modulus
    let e: BigUint = "65537".parse().unwrap();
    let d: BigUint = "5617843187844953170308463622230283376298685".parse().unwrap();

    let message = "Rosetta Code!";
    show("message", message);

    let hex: String = message.bytes().map(|b| format!("{:02x}", b)).collect();
    show("hex data", &format!("b'{}'", hex));

    let plain = BigUint::from_bytes_be(message.as_bytes());
    show("plain text integer", &plain.to_string());

    let encrypted = mod_exp(&plain, &e, &n).unwrap();
    show("encrypted text integer", &encrypted.to_string());

    let decrypted = mod_exp(&encrypted, &d, &n).unwrap();
    show("decrypted text integer", &decrypted.to_string());

    show("message", &String::from_utf8(decrypted.to_bytes_be()).unwrap());
}
